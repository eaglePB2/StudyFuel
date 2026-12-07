import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/merchant_menu_screen.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';

import '../../support/browse_harness.dart' show settle;
import '../../support/partner_menu_harness.dart';

FakePartnerMenuRepo _repo() => FakePartnerMenuRepo([
  food(id: 1, name: 'Nasi Lemak', stock: 12),
  food(id: 2, name: 'Teh Tarik', priceSen: 250, stock: 3),
  food(id: 3, name: 'Roti Canai', priceSen: 300, stock: 0),
  food(id: 4, name: 'Mee Goreng', priceSen: 700, stock: 9, active: false),
]);

Finder _inRow(int id, String text) => find.descendant(
  of: find.byKey(Key('food-row-$id')),
  matching: find.text(text),
);

Future<PartnerMenu> _one() async =>
    PartnerMenu(items: [food()], counts: countsOf([food()]), lowStockThreshold: 5);

const _offline =
    'Could not reach the server. Check your connection and try again.';

void main() {
  group('states', () {
    testWidgets('loading shows a labelled skeleton, then the rows', (t) async {
      final gate = Completer<void>();
      final repo = _repo()
        ..onList = (f, q) async {
          await gate.future;
          return _one();
        };
      await pumpMenu(t, repo);
      expect(find.bySemanticsLabel('Loading your menu'), findsOneWidget);
      expect(find.byKey(const Key('food-row-1')), findsNothing);
      gate.complete();
      await settle(t);
      expect(find.byKey(const Key('food-row-1')), findsOneWidget);
    });

    testWidgets('empty menu invites the first food', (t) async {
      await pumpMenu(t, FakePartnerMenuRepo());
      expect(find.text('No food yet'), findsOneWidget);
      expect(find.text('Add food'), findsWidgets);
    });

    testWidgets('empty filter result offers Clear filters', (t) async {
      final repo = FakePartnerMenuRepo([food(id: 1)]);
      await pumpMenu(t, repo);
      await tapKey(t, 'menu-chip-off');
      expect(find.text('Nothing matches'), findsOneWidget);
      await t.tap(find.text('Clear filters'));
      await pumpMore(t);
      expect(find.byKey(const Key('food-row-1')), findsOneWidget);
      expect(repo.lists.last.filter, MenuFilter.all);
    });

    testWidgets('pull-to-refresh reloads a short list', (t) async {
      final repo = FakePartnerMenuRepo([food(id: 1), food(id: 2)]);
      await pumpMenu(t, repo);
      await pumpMore(t);
      final before = repo.lists.length;
      await t.fling(find.byKey(const Key('food-row-1')), const Offset(0, 300), 1000);
      await pumpMore(t);
      expect(repo.lists.length, before + 1);
    });

    testWidgets('pull-to-refresh reloads an empty list', (t) async {
      final repo = FakePartnerMenuRepo();
      await pumpMenu(t, repo);
      await pumpMore(t);
      final before = repo.lists.length;
      await t.fling(find.text('No food yet'), const Offset(0, 300), 1000);
      await pumpMore(t);
      expect(repo.lists.length, before + 1);
    });

    testWidgets('error shows copy, Try again recovers', (t) async {
      var fail = true;
      final repo = _repo()
        ..onList = (f, q) async {
          if (fail) throw const ApiNetworkException();
          return _one();
        };
      await pumpMenu(t, repo);
      expect(find.text(_offline), findsOneWidget);
      fail = false;
      await t.tap(find.text('Try again'));
      await pumpMore(t);
      expect(find.byKey(const Key('food-row-1')), findsOneWidget);
    });

    testWidgets('a failed refresh keeps the rows and shows the offline banner', (
      t,
    ) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      expect(find.text('Offline, pull down to retry'), findsNothing);
      repo.onList = (f, q) async => throw const ApiNetworkException();
      await t.drag(find.byType(ListView).last, const Offset(0, 400));
      await pumpMore(t);
      expect(find.text('Offline, pull down to retry'), findsOneWidget);
      expect(find.byKey(const Key('food-row-1')), findsOneWidget);
    });
  });

  group('filters and search', () {
    testWidgets('each chip asks the repo for its filter', (t) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      expect(repo.lists.first.filter, MenuFilter.all);
      for (final f in [MenuFilter.on, MenuFilter.off, MenuFilter.lowStock]) {
        await tapKey(t, 'menu-chip-${f.name}');
        expect(repo.lists.last.filter, f);
      }
      await tapKey(t, 'menu-chip-all');
      expect(repo.lists.last.filter, MenuFilter.all);
    });

    testWidgets('filtering swaps the rows', (t) async {
      await pumpMenu(t, _repo());
      await tapKey(t, 'menu-chip-off');
      expect(find.byKey(const Key('food-row-4')), findsOneWidget);
      expect(find.byKey(const Key('food-row-1')), findsNothing);
    });

    testWidgets('search sends q after the debounce, trimmed', (t) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      await t.enterText(find.byType(TextField).first, '  teh ');
      await t.pump(const Duration(milliseconds: 100));
      expect(repo.lists.length, 1); // not yet
      await pumpDebounce(t);
      expect(repo.lists.last.q, 'teh');
      expect(find.byKey(const Key('food-row-2')), findsOneWidget);
      expect(find.byKey(const Key('food-row-1')), findsNothing);
    });

    testWidgets('chip counts come from meta.counts, not the visible rows', (
      t,
    ) async {
      await pumpMenu(t, _repo());
      await tapKey(t, 'menu-chip-off'); // one row visible
      expect(find.text('All 4'), findsOneWidget);
      expect(find.text('On menu 3'), findsOneWidget);
      expect(find.text('Off menu 1'), findsOneWidget);
      expect(find.text('Low stock 2'), findsOneWidget);
    });
  });

  group('admin-hidden food', () {
    FakePartnerMenuRepo hiddenRepo() => FakePartnerMenuRepo([
      food(id: 1, name: 'Nasi Lemak'),
      food(id: 2, name: 'Teh Tarik', hiddenReason: 'Photo breaks the rules'),
    ]);

    testWidgets('row shows the badge (icon and text); others do not', (t) async {
      await pumpMenu(t, hiddenRepo());
      expect(_inRow(2, 'Hidden by admin'), findsOneWidget);
      expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
      expect(_inRow(1, 'Hidden by admin'), findsNothing);
    });

    testWidgets('counts and the Off filter agree: it is Off, not On', (t) async {
      final repo = hiddenRepo();
      await pumpMenu(t, repo);
      expect(find.text('On menu 1'), findsOneWidget);
      expect(find.text('Off menu 1'), findsOneWidget);
      await tapKey(t, 'menu-chip-off');
      expect(find.byKey(const Key('food-row-2')), findsOneWidget);
    });

    testWidgets('its switch stays usable and the counts do not move', (t) async {
      final repo = hiddenRepo();
      await pumpMenu(t, repo);
      await tapKey(t, 'food-switch-2');
      await pumpMore(t);
      expect(repo.updates.single.patch, {'is_active': false});
      expect(find.text('On menu 1'), findsOneWidget);
      expect(find.text('Off menu 1'), findsOneWidget);
    });
  });

  group('low-stock banner', () {
    testWidgets('shows the count and selects the Low filter on tap', (t) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      expect(find.text('2 foods low on stock'), findsOneWidget);
      await tapKey(t, 'menu-low-stock-banner');
      expect(repo.lists.last.filter, MenuFilter.lowStock);
      expect(find.byKey(const Key('food-row-2')), findsOneWidget);
      expect(find.byKey(const Key('food-row-1')), findsNothing);
      // Already on that filter: the banner is not repeated.
      expect(find.byKey(const Key('menu-low-stock-banner')), findsNothing);
    });

    testWidgets('is absent when nothing is low', (t) async {
      await pumpMenu(t, FakePartnerMenuRepo([food(stock: 50)]));
      expect(find.byKey(const Key('menu-low-stock-banner')), findsNothing);
    });

    testWidgets('says "1 food" for one', (t) async {
      await pumpMenu(
        t,
        FakePartnerMenuRepo([food(stock: 2), food(id: 2, stock: 50)]),
      );
      expect(find.text('1 food low on stock'), findsOneWidget);
    });
  });

  group('rows', () {
    testWidgets('stock lines: left, Low, Sold out, Off menu', (t) async {
      await pumpMenu(t, _repo());
      expect(_inRow(1, '12 left'), findsOneWidget);
      expect(_inRow(1, 'Low'), findsNothing);
      expect(_inRow(2, '3 left'), findsOneWidget);
      expect(_inRow(2, 'Low'), findsOneWidget);
      expect(_inRow(3, 'Sold out'), findsOneWidget);
      expect(_inRow(4, 'Off menu'), findsOneWidget);
      expect(_inRow(1, 'Off menu'), findsNothing);
    });

    testWidgets('tap opens Edit; returning refreshes the list', (t) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      final before = repo.lists.length;
      await tapKey(t, 'food-row-1');
      expect(find.text('Edit food'), findsWidgets);
      await t.tap(find.byType(BackButton));
      await pumpMore(t);
      expect(find.byKey(const Key('food-row-1')), findsOneWidget);
      expect(repo.lists.length, greaterThan(before));
    });
  });

  group('switch', () {
    Switch sw(WidgetTester t, int id) =>
        t.widget<Switch>(find.byKey(Key('food-switch-$id')));

    testWidgets('flips at once, PATCHes {is_active}, then settles', (t) async {
      final gate = Completer<void>();
      final repo = _repo();
      repo.onUpdate = (id, patch) async {
          await gate.future;
          final saved = food(id: id, active: patch['is_active'] as bool);
          repo.items = [for (final f in repo.items) f.id == id ? saved : f];
          return saved;
        };
      await pumpMenu(t, repo);
      expect(sw(t, 1).value, isTrue);
      await t.tap(find.byKey(const Key('food-switch-1')));
      await t.pump();
      expect(sw(t, 1).value, isFalse); // optimistic
      expect(sw(t, 1).onChanged, isNull); // disabled while in flight
      expect(find.text('Off menu 2'), findsOneWidget); // counts moved too
      expect(repo.updates.single.patch, {'is_active': false});
      gate.complete();
      await pumpMore(t);
      expect(sw(t, 1).onChanged, isNotNull);
      expect(_inRow(1, 'Off menu'), findsOneWidget);
    });

    testWidgets('a second tap while in flight sends nothing', (t) async {
      final gate = Completer<void>();
      final repo = _repo()
        ..onUpdate = (id, patch) async {
          await gate.future;
          return food(id: id, active: false);
        };
      await pumpMenu(t, repo);
      await t.tap(find.byKey(const Key('food-switch-1')));
      await t.pump();
      await t.tap(find.byKey(const Key('food-switch-1')), warnIfMissed: false);
      await t.pump();
      expect(repo.updates.length, 1);
      gate.complete();
      await pumpMore(t);
    });

    testWidgets('failure rolls back and shows a snackbar', (t) async {
      final repo = _repo()
        ..onUpdate = (id, patch) async => throw const ApiNetworkException();
      await pumpMenu(t, repo);
      await t.tap(find.byKey(const Key('food-switch-1')));
      await pumpMore(t);
      expect(sw(t, 1).value, isTrue);
      expect(find.text('On menu 3'), findsOneWidget); // counts restored
      expect(find.text(_offline), findsOneWidget);
      expect(sw(t, 1).onChanged, isNotNull);
    });

    // MENU-101: a refresh lands while the PATCH is in flight.
    Future<void> refreshMidFlight(WidgetTester t) async {
      final c = ProviderScope.containerOf(
        t.element(find.byType(MerchantMenuScreen)),
      );
      await c.read(partnerMenuProvider.notifier).refresh();
      await t.pump();
    }

    testWidgets('refresh mid-PATCH then PATCH fails: counts and switch '
        'are the server truth', (t) async {
      final gate = Completer<void>();
      final repo = _repo()
        ..onUpdate = (id, patch) async {
          await gate.future;
          throw const ApiNetworkException();
        };
      await pumpMenu(t, repo);
      await t.tap(find.byKey(const Key('food-switch-1')));
      await t.pump();
      await refreshMidFlight(t);
      gate.complete();
      await pumpMore(t);
      expect(sw(t, 1).value, isTrue);
      expect(find.text('On menu 3'), findsOneWidget);
      expect(find.text('Off menu 1'), findsOneWidget);
      expect(find.text(_offline), findsOneWidget);
    });

    testWidgets('refresh mid-PATCH then PATCH succeeds: counts and switch '
        'are the server truth', (t) async {
      final gate = Completer<void>();
      final repo = _repo();
      repo.onUpdate = (id, patch) async {
        await gate.future;
        final saved = food(id: id, active: false);
        repo.items = [for (final f in repo.items) f.id == id ? saved : f];
        return saved;
      };
      await pumpMenu(t, repo);
      await t.tap(find.byKey(const Key('food-switch-1')));
      await t.pump();
      await refreshMidFlight(t);
      gate.complete();
      await pumpMore(t);
      expect(sw(t, 1).value, isFalse);
      expect(find.text('On menu 2'), findsOneWidget);
      expect(find.text('Off menu 2'), findsOneWidget);
    });

    testWidgets('404 says the food is gone and reloads', (t) async {
      final repo = _repo()
        ..onUpdate = (id, patch) async =>
            throw const ApiUnknownException('gone', 'not_found');
      await pumpMenu(t, repo);
      final before = repo.lists.length;
      await t.tap(find.byKey(const Key('food-switch-1')));
      await pumpMore(t);
      expect(find.text('That food no longer exists.'), findsOneWidget);
      expect(repo.lists.length, greaterThan(before));
    });
  });

  group('quick stock', () {
    testWidgets('long-press opens it; stepper + Update sends PATCH {stock}', (
      t,
    ) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      await t.longPress(find.byKey(const Key('food-row-2')));
      await pumpMore(t);
      expect(find.text('Update stock'), findsOneWidget);
      await t.tap(find.byTooltip('Increase quantity of Teh Tarik'));
      await t.pump();
      await t.tap(find.text('Update stock'));
      await pumpMore(t);
      expect(repo.updates.single.patch, {'stock': 4});
      expect(find.text('Update stock'), findsNothing); // closed
      expect(_inRow(2, '4 left'), findsOneWidget);
    });

    testWidgets('overflow menu opens it; +10 works', (t) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      await t.tap(find.byKey(const Key('food-more-2')));
      await pumpMore(t);
      await t.tap(find.text('Quick stock'));
      await pumpMore(t);
      await t.tap(find.text('+10'));
      await t.pump();
      await t.tap(find.text('Update stock'));
      await pumpMore(t);
      expect(repo.updates.single.patch, {'stock': 13});
      expect(_inRow(2, '13 left'), findsOneWidget);
      expect(_inRow(2, 'Low'), findsNothing);
    });

    testWidgets('Sold out (0) sets zero', (t) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      await t.longPress(find.byKey(const Key('food-row-1')));
      await pumpMore(t);
      await t.tap(find.text('Sold out (0)'));
      await t.pump();
      await t.tap(find.text('Update stock'));
      await pumpMore(t);
      expect(repo.updates.single.patch, {'stock': 0});
    });

    testWidgets('overflow Edit opens the form', (t) async {
      await pumpMenu(t, _repo());
      await t.tap(find.byKey(const Key('food-more-1')));
      await pumpMore(t);
      await t.tap(find.text('Edit'));
      await pumpMore(t);
      expect(find.byKey(const Key('food-save')), findsOneWidget);
    });

    testWidgets('failure shows inline and keeps the sheet open', (t) async {
      final repo = _repo()
        ..onUpdate = (id, patch) async => throw const ApiServerException(500);
      await pumpMenu(t, repo);
      await t.longPress(find.byKey(const Key('food-row-2')));
      await pumpMore(t);
      await t.tap(find.text('Update stock'));
      await pumpMore(t);
      expect(
        find.text('Something went wrong on our side. Please try again shortly.'),
        findsOneWidget,
      );
      expect(find.text('Update stock'), findsOneWidget);
    });

    testWidgets('an empty value is rejected without a request', (t) async {
      final repo = _repo();
      await pumpMenu(t, repo);
      await t.longPress(find.byKey(const Key('food-row-2')));
      await pumpMore(t);
      await t.enterText(find.byType(TextField).last, '');
      await t.tap(find.text('Update stock'));
      await pumpMore(t);
      expect(find.text('Enter a stock from 0 to 9999.'), findsOneWidget);
      expect(repo.updates, isEmpty);
    });
  });

  group('accessibility', () {
    testWidgets('a row reads as one sentence; switch and overflow are labelled', (
      t,
    ) async {
      final h = t.ensureSemantics();
      await pumpMenu(t, _repo());
      expect(
        find.bySemanticsLabel(
          'Teh Tarik, RM 2.50, 3 left, low stock, on the menu',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Mee Goreng, RM 7.00, 9 left, off the menu'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('On the menu: Teh Tarik'), findsOneWidget);
      expect(find.byTooltip('More actions for Teh Tarik'), findsOneWidget);
      h.dispose();
    });

    testWidgets('switch exposes its toggled state', (t) async {
      final h = t.ensureSemantics();
      await pumpMenu(t, _repo());
      SemanticsNode node(int id) =>
          t.getSemantics(find.byKey(Key('food-switch-$id')));
      expect(node(1).flagsCollection.isToggled.name, 'isTrue');
      expect(node(4).flagsCollection.isToggled.name, 'isFalse');
      h.dispose();
    });

    testWidgets('switch, overflow and stepper buttons are at least 48 dp', (
      t,
    ) async {
      await pumpMenu(t, _repo());
      for (final k in ['food-switch-1', 'food-more-1']) {
        final s = t.getSize(find.byKey(Key(k)));
        expect(s.width, greaterThanOrEqualTo(48), reason: k);
        expect(s.height, greaterThanOrEqualTo(48), reason: k);
      }
      await t.longPress(find.byKey(const Key('food-row-1')));
      await pumpMore(t);
      for (final tip in [
        'Increase quantity of Nasi Lemak',
        'Decrease quantity of Nasi Lemak',
      ]) {
        final s = t.getSize(find.byTooltip(tip));
        expect(s.width, greaterThanOrEqualTo(48), reason: tip);
        expect(s.height, greaterThanOrEqualTo(48), reason: tip);
      }
    });

    testWidgets('2.0x text: no overflow on the list or quick stock', (t) async {
      await pumpMenu(t, _repo(), textScale: 2.0, size: const Size(360, 1600));
      expect(t.takeException(), isNull);
      await t.longPress(find.byKey(const Key('food-row-2')));
      await pumpMore(t);
      expect(find.text('Update stock'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('dark theme renders the list', (t) async {
      await pumpMenu(t, _repo(), themeMode: ThemeMode.dark);
      expect(find.byKey(const Key('food-row-1')), findsOneWidget);
      expect(find.byType(MerchantMenuScreen), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}
