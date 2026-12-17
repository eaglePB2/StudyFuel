import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/merchant_orders/merchant_orders_screen.dart';
import 'package:studyfuel/features/merchant_orders/new_order_alert.dart';
import 'package:studyfuel/features/merchant_orders/providers/partner_orders_providers.dart';
import 'package:studyfuel/features/merchant_store/pause_chip.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';

import '../../support/browse_harness.dart';
import '../../support/orders_harness.dart' show setBackground;
import '../../support/partner_harness.dart';
import '../../support/partner_store_harness.dart';

Finder _button(String label) => find.widgetWithText(SfButton, label);

FakePartnerRepo _repoWith(List<(int, String)> active) =>
    FakePartnerRepo()
      ..onList = (scope, page) async => scope == OrdersScope.active
          ? partnerPage([
              for (final (id, s) in active) partnerOrder(id: id, status: s),
            ])
          : partnerPage(const []);

ProviderContainer _container(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(MerchantOrdersScreen)));

double _pillCentre(WidgetTester t) =>
    t.getCenter(find.byType(SegmentedButton<OrdersScope>)).dx;

double _screenCentre(WidgetTester t) =>
    t.getCenter(find.byType(MerchantOrdersScreen)).dx;

void main() {
  group('scope pill and loading', () {
    testWidgets('pill stays centred while History loads, then empty', (
      t,
    ) async {
      final gate = Completer<void>();
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async {
          if (scope == OrdersScope.active) return partnerPage(const []);
          await gate.future;
          return partnerPage(const []);
        };
      await pumpPartner(t, repo: repo);
      expect(find.text('No orders waiting'), findsOneWidget);
      expect(_pillCentre(t), closeTo(_screenCentre(t), 1));

      // History pending: pill still centred, skeleton really on screen.
      await t.tap(find.text('History'));
      await t.pump();
      expect(find.bySemanticsLabel('Loading orders'), findsOneWidget);
      expect(_pillCentre(t), closeTo(_screenCentre(t), 1));
      expect(t.getSize(find.byType(SfSkeleton).first).width, greaterThan(100));

      // History loaded empty: empty state, pill unmoved.
      gate.complete();
      await settle(t);
      expect(find.text('No handed-over orders yet'), findsOneWidget);
      expect(_pillCentre(t), closeTo(_screenCentre(t), 1));
    });

    testWidgets('pill stays centred when the list errors', (t) async {
      final repo = FakePartnerRepo()
        ..onList = (s, p) async => throw const ApiNetworkException();
      await pumpPartner(t, repo: repo);
      expect(find.text('Try again'), findsOneWidget);
      expect(_pillCentre(t), closeTo(_screenCentre(t), 1));
    });

    testWidgets('pill stays centred with data', (t) async {
      await pumpPartner(t, repo: _repoWith([(501, 'paid')]));
      expect(find.byType(SfPartnerOrderCard), findsOneWidget);
      expect(_pillCentre(t), closeTo(_screenCentre(t), 1));
    });
  });

  group('states', () {
    testWidgets('loading shows a labelled skeleton, then the cards', (t) async {
      final gate = Completer<void>();
      final repo = FakePartnerRepo()
        ..onList = (s, p) async {
          await gate.future;
          return partnerPage([partnerOrder(id: 1), partnerOrder(id: 2)]);
        };
      await pumpPartner(t, repo: repo);
      expect(find.bySemanticsLabel('Loading orders'), findsOneWidget);
      expect(find.byType(SfPartnerOrderCard), findsNothing);
      // Scan is there before anything has loaded.
      expect(_button('Scan'), findsOneWidget);

      gate.complete();
      await settle(t);
      expect(find.byType(SfPartnerOrderCard), findsNWidgets(2));
    });

    testWidgets('empty active list says what to expect', (t) async {
      await pumpPartner(t);
      expect(find.text('No orders waiting'), findsOneWidget);
      expect(
        find.text('New paid orders appear here automatically.'),
        findsOneWidget,
      );
    });

    testWidgets('error shows copy and Try again recovers', (t) async {
      var fail = true;
      final repo = FakePartnerRepo()
        ..onList = (s, p) async {
          if (fail) throw const ApiNetworkException();
          return partnerPage([partnerOrder()]);
        };
      await pumpPartner(t, repo: repo);
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(_button('Scan'), findsOneWidget);

      fail = false;
      await tapAndSettle(t, find.text('Try again'));
      expect(find.byType(SfPartnerOrderCard), findsOneWidget);
    });

    testWidgets('active cards show code, customer, items and a count badge', (
      t,
    ) async {
      await pumpPartner(
        t,
        repo: _repoWith([(501, 'paid'), (502, 'preparing')]),
      );
      expect(find.text('SF-000501'), findsOneWidget);
      expect(find.text('Aina R.'), findsNWidgets(2));
      expect(
        find.textContaining('Nasi Lemak Ayam', findRichText: true),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('2')),
        findsOneWidget,
      );
    });

    testWidgets('a card is one merged node, the action its own', (t) async {
      final handle = t.ensureSemantics();
      await pumpPartner(t, repo: _repoWith([(501, 'paid')]));
      expect(
        find.bySemanticsLabel(
          RegExp(
            r'^Order S F, 0, 0, 0, 5, 0, 1, order received, Aina R\., '
            r'2 Nasi Lemak Ayam, 1 Teh Tarik',
          ),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Start preparing'), findsWidgets);
      handle.dispose();
    });

    testWidgets('history lists handed-over rows without actions', (t) async {
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async => scope == OrdersScope.history
            ? partnerPage([
                partnerOrder(
                  id: 7,
                  status: 'collected',
                  collectedAt: '2026-12-02T09:40:00+08:00',
                ),
              ])
            : partnerPage(const []);
      await pumpPartner(t, repo: repo);
      await tapAndSettle(t, find.text('History'));
      expect(repo.lists.last, (OrdersScope.history, 1));
      expect(find.text('#SF-000007'), findsOneWidget);
      expect(find.textContaining('Handed over'), findsOneWidget);
      expect(find.byType(SfPartnerOrderCard), findsNothing);
      expect(_button('Start preparing'), findsNothing);
    });

    testWidgets('history shows a Refunded badge on a refunded order', (
      t,
    ) async {
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async => scope == OrdersScope.history
            ? partnerPage([
                partnerOrder(
                  id: 8,
                  status: 'refunded',
                  refundedAt: '2026-12-02T10:00:00+08:00',
                ),
              ])
            : partnerPage(const []);
      await pumpPartner(t, repo: repo);
      await tapAndSettle(t, find.text('History'));
      expect(find.text('Refunded'), findsOneWidget);
      expect(find.byIcon(Icons.undo), findsOneWidget);
      expect(find.textContaining('Refunded '), findsOneWidget);
      expect(_button('Start preparing'), findsNothing);
    });

    testWidgets('a refunded order in the active feed is dropped', (t) async {
      final repo = _repoWith([(501, 'paid'), (502, 'refunded')]);
      await pumpPartner(t, repo: repo);
      expect(find.text('SF-000501'), findsOneWidget);
      expect(find.text('SF-000502'), findsNothing);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('empty history', (t) async {
      await pumpPartner(t);
      await tapAndSettle(t, find.text('History'));
      expect(find.text('No handed-over orders yet'), findsOneWidget);
    });

    testWidgets('a failed refresh keeps the cards and says offline', (t) async {
      final repo = _repoWith([(501, 'paid')]);
      await pumpPartner(t, repo: repo);
      repo.onList = (s, p) async => throw const ApiNetworkException();
      await _container(t)
          .read(partnerOrdersProvider(OrdersScope.active).notifier)
          .refresh();
      await settle(t);
      expect(find.byType(SfPartnerOrderCard), findsOneWidget);
      expect(find.text('Offline, retrying'), findsOneWidget);
    });
  });

  group('actions', () {
    testWidgets('one primary action per status', (t) async {
      await pumpPartner(
        t,
        // Taller than the default: the status chip takes room from the list,
        // and a lazy list only builds the cards on screen.
        size: const Size(360, 1000),
        repo: _repoWith([(1, 'paid'), (2, 'preparing'), (3, 'ready')]),
      );
      expect(_button('Start preparing'), findsOneWidget);
      expect(_button('Mark ready'), findsOneWidget);
      expect(_button('Hand over'), findsOneWidget);
    });

    testWidgets('Start preparing advances and reloads the list', (t) async {
      final repo = _repoWith([(501, 'paid')]);
      await pumpPartner(t, repo: repo);
      final loads = repo.lists.length;
      await tapAndSettle(t, _button('Start preparing'));
      expect(repo.advanced, [(501, OrderStatus.preparing)]);
      expect(repo.lists.length, greaterThan(loads));
    });

    testWidgets('Mark ready advances to ready', (t) async {
      final repo = _repoWith([(502, 'preparing')]);
      await pumpPartner(t, repo: repo);
      await tapAndSettle(t, _button('Mark ready'));
      expect(repo.advanced, [(502, OrderStatus.ready)]);
    });

    testWidgets('Hand over opens the scanner, not an advance', (t) async {
      final repo = _repoWith([(503, 'ready')]);
      final app = await pumpPartner(t, repo: repo);
      await tapAndSettle(t, _button('Hand over'));
      expect(topPath(app.router), '/merchant/scan');
      expect(repo.advanced, isEmpty);
    });

    testWidgets('the Scan button opens the scanner', (t) async {
      final app = await pumpPartner(t);
      await tapAndSettle(t, _button('Scan'));
      expect(topPath(app.router), '/merchant/scan');
    });

    testWidgets(
      'a second tap while in flight sends nothing and shows progress',
      (t) async {
        final gate = Completer<PartnerOrder>();
        final repo = _repoWith([(501, 'paid')])
          ..onAdvance = (id, status) => gate.future;
        await pumpPartner(t, repo: repo);

        await t.tap(_button('Start preparing'));
        await t.pump();
        await t.tap(find.byType(SfButton).last, warnIfMissed: false);
        await t.pump();
        expect(repo.advanced, hasLength(1));
        expect(
          find.descendant(
            of: find.byType(SfPartnerOrderCard),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );

        gate.complete(partnerOrder(status: 'preparing'));
        await settle(t);
        expect(repo.advanced, hasLength(1));
      },
    );

    testWidgets('the notifier itself ignores a repeated advance', (t) async {
      final gate = Completer<PartnerOrder>();
      final repo = _repoWith([(501, 'paid')])
        ..onAdvance = (id, status) => gate.future;
      await pumpPartner(t, repo: repo);
      final notifier = _container(t).read(advancingProvider.notifier);
      final order = partnerOrder(id: 501);
      final first = notifier.advance(order);
      final second = await notifier.advance(order);
      expect(second, isNull);
      expect(repo.advanced, hasLength(1));
      gate.complete(partnerOrder(status: 'preparing'));
      await first;
      // Free again afterwards.
      await notifier.advance(order);
      expect(repo.advanced, hasLength(2));
    });

    testWidgets('422 invalid_transition reloads and says it moved on', (
      t,
    ) async {
      final repo = _repoWith([(501, 'paid')])
        ..onAdvance = (id, status) async => throw const ApiValidationException(
          'No.',
          code: 'invalid_transition',
        );
      await pumpPartner(t, repo: repo);
      final loads = repo.lists.length;
      await tapAndSettle(t, _button('Start preparing'));
      expect(find.text('Order already moved on'), findsOneWidget);
      expect(repo.lists.length, greaterThan(loads));
      // The button is usable again.
      expect(_button('Start preparing'), findsOneWidget);
    });

    testWidgets('another failure shows its message and no reload', (t) async {
      final repo = _repoWith([(501, 'paid')])
        ..onAdvance = (id, status) async => throw const ApiNetworkException();
      await pumpPartner(t, repo: repo);
      final loads = repo.lists.length;
      await tapAndSettle(t, _button('Start preparing'));
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(repo.lists.length, loads);
    });
  });

  group('polling and alerts', () {
    testWidgets('polls every 15 s; a new paid order alerts, the first load '
        'does not', (t) async {
      var ids = [1];
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async => scope == OrdersScope.active
            ? partnerPage([for (final i in ids) partnerOrder(id: i)])
            : partnerPage(const []);
      final app = await pumpPartner(t, repo: repo);
      expect(find.textContaining('New order'), findsNothing);
      expect(app.player.plays, 0);
      final loads = repo.lists.length;

      await t.pump(const Duration(seconds: 14));
      expect(repo.lists.length, loads);

      ids = [1, 2];
      await t.pump(const Duration(seconds: 1));
      await settle(t);
      expect(repo.lists.length, greaterThan(loads));
      expect(find.text('New order SF-000002'), findsOneWidget);
      expect(app.player.plays, 1);

      ids = [1, 2, 3, 4];
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.text('2 new orders'), findsNothing);
      expect(find.text('3 new orders'), findsOneWidget);

      await tapAndSettle(t, find.text('Dismiss'));
      expect(find.textContaining('new order'), findsNothing);
    });

    testWidgets('a failed poll shows the offline banner over the last good '
        'list; the next success clears it without a new alert', (t) async {
      var fail = false;
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async {
          if (fail && scope == OrdersScope.active) {
            throw const ApiNetworkException();
          }
          return scope == OrdersScope.active
              ? partnerPage([partnerOrder(id: 1)])
              : partnerPage(const []);
        };
      final app = await pumpPartner(t, repo: repo);
      expect(find.text('Offline, retrying'), findsNothing);

      fail = true;
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.text('Offline, retrying'), findsOneWidget);
      expect(find.byType(SfPartnerOrderCard), findsOneWidget);
      expect(app.player.plays, 0);

      fail = false;
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.text('Offline, retrying'), findsNothing);
      expect(find.byType(SfPartnerOrderCard), findsOneWidget);
      expect(find.textContaining('New order'), findsNothing);
      expect(app.player.plays, 0, reason: 'order 1 was already seen');
    });

    testWidgets('an order that arrives while offline alerts once on recovery',
        (t) async {
      var fail = false;
      var ids = [1];
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async {
          if (fail && scope == OrdersScope.active) {
            throw const ApiNetworkException();
          }
          return scope == OrdersScope.active
              ? partnerPage([for (final i in ids) partnerOrder(id: i)])
              : partnerPage(const []);
        };
      final app = await pumpPartner(t, repo: repo);
      fail = true;
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      ids = [1, 2];
      fail = false;
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(app.player.plays, 1);
      expect(find.text('New order SF-000002'), findsOneWidget);
    });

    testWidgets('polling stops while the app is in the background', (t) async {
      final repo = _repoWith([(1, 'paid')]);
      await pumpPartner(t, repo: repo);
      setBackground(t, on: true);
      final loads = repo.lists.length;
      await t.pump(const Duration(seconds: 45));
      expect(repo.lists.length, loads);
      setBackground(t, on: false);
      await settle(t);
      expect(repo.lists.length, greaterThan(loads));
    });

    testWidgets('alerts keep coming while History is shown', (t) async {
      var ids = [1];
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async => scope == OrdersScope.active
            ? partnerPage([for (final i in ids) partnerOrder(id: i)])
            : partnerPage(const []);
      final app = await pumpPartner(t, repo: repo);
      await tapAndSettle(t, find.text('History'));
      ids = [1, 2];
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(app.player.plays, 1);
    });

    testWidgets('mute toggle is saved and silences the sound', (t) async {
      var ids = [1];
      final repo = FakePartnerRepo()
        ..onList = (scope, page) async => scope == OrdersScope.active
            ? partnerPage([for (final i in ids) partnerOrder(id: i)])
            : partnerPage(const []);
      final app = await pumpPartner(t, repo: repo);
      expect(find.byTooltip('Sound on'), findsOneWidget);
      await tapAndSettle(t, find.byTooltip('Sound on'));
      expect(find.byTooltip('Sound off'), findsOneWidget);
      expect(
        _container(t).read(sharedPreferencesProvider).getBool(alertMutedKey),
        isTrue,
      );

      ids = [1, 2];
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.text('New order SF-000002'), findsOneWidget);
      expect(app.player.plays, 0);
    });

    testWidgets('a muted choice is restored', (t) async {
      await pumpPartner(t, prefs: {alertMutedKey: true});
      expect(find.byTooltip('Sound off'), findsOneWidget);
    });
  });

  group('pause chip', () {
    testWidgets('sits in the app bar and pauses from the Orders tab', (
      t,
    ) async {
      final repo = FakePartnerStoreRepo();
      await pumpPartner(t, storeRepo: repo);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(PauseChip),
        ),
        findsOneWidget,
      );
      expect(find.text('Taking orders'), findsOneWidget);
      await tapAndSettle(t, find.byType(PauseChip));
      await tapAndSettle(t, find.text('15 min'));
      expect(repo.pauses, [15]);
      expect(find.text('Paused · until 2:15 PM'), findsOneWidget);
    });

    testWidgets('an unreachable store never blocks the queue', (t) async {
      final repo = FakePartnerStoreRepo()
        ..failWith = const ApiNetworkException();
      await pumpPartner(
        t,
        storeRepo: repo,
        repo: _repoWith([(1, 'paid')]),
      );
      expect(find.text('Order status'), findsOneWidget);
      expect(_button('Start preparing'), findsOneWidget);
    });

    for (final (name, mode) in [
      ('light', ThemeMode.light),
      ('dark', ThemeMode.dark),
    ]) {
      testWidgets('paused at text scale 2.0 in $name: nothing overflows', (
        t,
      ) async {
        final clock = FakeClock();
        await pumpPartner(
          t,
          storeRepo: FakePartnerStoreRepo(
            storeOf(paused: true, pausedUntil: clock.inMinutes(15)),
            clock,
          ),
          repo: _repoWith([(1, 'paid')]),
          textScale: 2.0,
          themeMode: mode,
        );
        expect(t.takeException(), isNull);
        expect(find.text('Paused · until 2:15 PM'), findsOneWidget);
        expect(_button('Scan'), findsOneWidget);
      });
    }
  });

  group('layout', () {
    for (final (name, mode) in [
      ('light', ThemeMode.light),
      ('dark', ThemeMode.dark),
    ]) {
      testWidgets('text scale 2.0 in $name: cards grow, nothing overflows', (
        t,
      ) async {
        await pumpPartner(
          t,
          repo: _repoWith([(1, 'paid'), (2, 'preparing'), (3, 'ready')]),
          textScale: 2.0,
          themeMode: mode,
        );
        expect(t.takeException(), isNull);
        expect(find.byType(SfPartnerOrderCard), findsWidgets);
        expect(_button('Scan'), findsOneWidget);
      });
    }

    testWidgets('actions are at least 56 dp high', (t) async {
      await pumpPartner(t, repo: _repoWith([(1, 'paid')]));
      expect(
        t
            .getSize(
              find.descendant(
                of: find.byType(SfPartnerOrderCard),
                matching: find.byType(FilledButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(56),
      );
    });
  });
}
