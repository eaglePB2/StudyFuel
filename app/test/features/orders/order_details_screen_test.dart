import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/order_details_screen.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

import '../../support/browse_harness.dart';
import '../../support/orders_fixtures.dart';
import '../../support/orders_harness.dart';

Future<FakeOrdersRepo> _pump(
  WidgetTester t,
  String status, {
  Widget? screen,
  double textScale = 1.0,
}) async {
  final repo = FakeOrdersRepo()..onGet = ((id) async => orderOf(status));
  await pumpOrders(
    t,
    screen ?? const OrderDetailsScreen(id: 501),
    repo,
    textScale: textScale,
    size: tall,
  );
  return repo;
}

String _clock(WidgetTester t, String iso) =>
    clockLabel(t.element(find.byType(Scaffold).first), DateTime.parse(iso));

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await settle(t);
}

void main() {
  group('per status', () {
    testWidgets('paid: received, QR + code, ready estimate, no banner', (
      t,
    ) async {
      await _pump(t, 'paid');
      expect(find.text('Kopi Corner (demo)'), findsOneWidget);
      expect(find.text('#SF-7K3Q9P'), findsOneWidget);
      expect(find.bySemanticsLabel('Order status: Order received'), findsOneWidget);
      final qr = t.widget<SfQrPanel>(find.byType(SfQrPanel));
      expect(qr.data, 'studyfuel:pickup:tok43');
      expect(qr.semanticLabel, 'Pickup QR code for order SF-7K3Q9P');
      final code = t.widget<SelectableText>(find.byType(SelectableText));
      expect(code.data, 'SF-7K3Q9P');
      expect(
        code.style!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        find.text('Ready around ${_clock(t, '2026-12-01T09:31:10+08:00')}'),
        findsOneWidget,
      );
      expect(find.byType(SfInlineBanner), findsNothing);
    });

    testWidgets('preparing: QR, estimate, timeline times', (t) async {
      await _pump(t, 'preparing');
      expect(find.byType(SfQrPanel), findsOneWidget);
      expect(find.textContaining('Ready around'), findsOneWidget);
      expect(find.text(_clock(t, '2026-12-01T09:01:10+08:00')), findsOneWidget);
      expect(find.text(_clock(t, '2026-12-01T09:10:00+08:00')), findsOneWidget);
      expect(find.text('Not yet'), findsNWidgets(2));
      expect(find.byType(SfInlineBanner), findsNothing);
    });

    testWidgets('ready: banner names the stall, no estimate, QR stays', (
      t,
    ) async {
      await _pump(t, 'ready');
      expect(
        find.text('Ready! Show this code at Kopi Corner (demo).'),
        findsOneWidget,
      );
      expect(find.byType(SfQrPanel), findsOneWidget);
      expect(find.textContaining('Ready around'), findsNothing);
      expect(find.text(_clock(t, '2026-12-01T09:30:00+08:00')), findsOneWidget);
      expect(find.text('Not yet'), findsOneWidget);
    });

    testWidgets('collected: never a QR, even if the token leaked', (t) async {
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async => Order.fromJson({
          ...orderDetailJson(status: 'collected', pickupToken: 'leak'),
        }));
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      expect(find.byType(SfQrPanel), findsNothing);
      expect(find.byType(SelectableText), findsNothing);
      expect(find.byType(SfInlineBanner), findsNothing);
      expect(find.textContaining('Ready around'), findsNothing);
      expect(find.text('#SF-7K3Q9P'), findsOneWidget);
    });

    testWidgets('refunded: notice with date and reason, no QR, no rating, '
        'no progress', (t) async {
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async => Order.fromJson({
          ...orderDetailJson(status: 'refunded', pickupToken: 'leak'),
          // Hostile: the app must not trust can_rate on a refunded order.
          'can_rate': true,
          'refund': {
            'at': '2026-12-02T10:00:00+08:00',
            'reason': 'Stall closed early',
          },
        }));
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      final ctx = t.element(find.byType(Scaffold).first);
      final date = dateLabel(ctx, DateTime.parse('2026-12-02T10:00:00+08:00'));
      expect(
        find.text('Refunded on $date: Stall closed early'),
        findsOneWidget,
      );
      expect(find.text('Refunded'), findsOneWidget);
      expect(find.byIcon(Icons.undo), findsOneWidget);
      expect(find.byType(SfQrPanel), findsNothing);
      expect(find.text('Rate this item'), findsNothing);
      expect(find.text('Progress'), findsNothing);
      expect(find.textContaining('Ready around'), findsNothing);
    });

    for (final (name, refund, notice) in <(String, Object?, String)>[
      ('no refund object', null, 'Refunded'),
      ('bad at, with reason', {'at': 'nope', 'reason': 'Closed'}, 'Refunded: Closed'),
      ('missing at, with reason', {'reason': 'Closed'}, 'Refunded: Closed'),
      ('missing at, no reason', <String, dynamic>{}, 'Refunded'),
      ('refund is not an object', 'oops', 'Refunded'),
    ]) {
      testWidgets('refunded, $name: lenient notice, never throws', (t) async {
        final repo = FakeOrdersRepo()
          ..onGet = ((id) async => Order.fromJson({
            ...orderDetailJson(status: 'refunded'),
            'refund': refund,
          }));
        await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
        expect(t.takeException(), isNull);
        expect(find.byType(SfErrorState), findsNothing);
        expect(
          find.descendant(
            of: find.byType(SfInlineBanner),
            matching: find.text(notice),
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('refunded, valid at without reason: date only', (t) async {
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async => Order.fromJson({
          ...orderDetailJson(status: 'refunded'),
          'refund': {'at': '2026-12-02T10:00:00+08:00'},
        }));
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      final ctx = t.element(find.byType(Scaffold).first);
      final date = dateLabel(ctx, DateTime.parse('2026-12-02T10:00:00+08:00'));
      expect(find.text('Refunded on $date'), findsOneWidget);
    });

    testWidgets('active but no token: no QR', (t) async {
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async => orderOf('paid', pickupToken: null));
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      expect(find.byType(SfQrPanel), findsNothing);
    });

    testWidgets('items with line totals and the total', (t) async {
      await _pump(t, 'paid');
      expect(find.text('2× Nasi Lemak Ayam'), findsOneWidget);
      expect(find.text('RM 17.00'), findsNWidgets(2));
      expect(find.text('Total'), findsOneWidget);
    });

    testWidgets('timeline steps are text and icon, not colour only', (t) async {
      await _pump(t, 'preparing');
      for (final s in ['Order received', 'Ready', 'Collected']) {
        expect(find.text(s), findsOneWidget);
      }
      expect(find.text('Preparing'), findsNWidgets(2), reason: 'badge + step');
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
      expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(2));
    });

    testWidgets('2.0x text scale does not overflow', (t) async {
      await _pump(t, 'ready', textScale: 2);
      expect(t.takeException(), isNull);
    });
  });

  group('states', () {
    testWidgets('loading skeleton is labelled', (t) async {
      final gate = Completer<Order>();
      final repo = FakeOrdersRepo()..onGet = ((id) => gate.future);
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      expect(find.bySemanticsLabel('Loading order'), findsOneWidget);
      gate.complete(orderOf('paid'));
      await settle(t);
      expect(find.text('#SF-7K3Q9P'), findsOneWidget);
    });

    testWidgets('404 and a bad id show not available', (t) async {
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async =>
            throw const ApiUnknownException('x', 'not_found'));
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      expect(find.text('This order is no longer available'), findsOneWidget);
      expect(find.byType(SfErrorState), findsNothing);
      await pumpOrders(t, const OrderDetailsScreen(id: null), repo);
      expect(find.text('This order is no longer available'), findsOneWidget);
    });

    for (final s in ['pending_payment', 'expired', 'cancelled', 'failed']) {
      testWidgets('an unpaid order ($s) is not shown', (t) async {
        final repo = FakeOrdersRepo()
          ..onGet = ((id) async => Order.fromJson(orderDetailJson(status: s)));
        await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
        expect(find.text('This order is no longer available'), findsOneWidget);
        expect(find.byType(SfQrPanel), findsNothing);
      });
    }

    testWidgets('error shows mapped copy; Try again reloads', (t) async {
      var fail = true;
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async {
          if (fail) throw const ApiServerException(500);
          return orderOf('paid');
        });
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      expect(find.byType(SfErrorState), findsOneWidget);
      expect(
        find.text('Something went wrong on our side. Please try again shortly.'),
        findsOneWidget,
      );
      fail = false;
      await t.tap(find.text('Try again'));
      await settle(t);
      expect(find.text('#SF-7K3Q9P'), findsOneWidget);
    });
  });

  group('semantics', () {
    testWidgets('the status text is a live region; the screen is not', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await _pump(t, 'preparing');
      final status = t.getSemantics(
        find.bySemanticsLabel('Order status: Preparing'),
      );
      expect(status.flagsCollection.isLiveRegion, isTrue);
      final live = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.liveRegion == true,
      );
      expect(live, findsOneWidget, reason: 'only the status text');
      handle.dispose();
    });

    testWidgets('the ready banner also announces itself', (t) async {
      await _pump(t, 'ready');
      final live = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.liveRegion == true,
      );
      expect(live, findsNWidgets(2), reason: 'status + ready banner');
    });
  });

  group('polling', () {
    testWidgets('refreshes every 15 s while active', (t) async {
      final repo = await _pump(t, 'paid');
      expect(repo.gets, 1);
      await t.pump(const Duration(seconds: 14));
      expect(repo.gets, 1);
      await t.pump(const Duration(seconds: 1));
      expect(repo.gets, 2);
      await t.pump(const Duration(seconds: 15));
      expect(repo.gets, 3);
      expect(find.text('#SF-7K3Q9P'), findsOneWidget, reason: 'silent');
    });

    testWidgets('picks up the new status and stops at collected', (t) async {
      var status = 'paid';
      final repo = FakeOrdersRepo()..onGet = ((id) async => orderOf(status));
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      expect(find.byType(SfInlineBanner), findsNothing);

      status = 'ready';
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.textContaining('Ready! Show this code'), findsOneWidget);
      expect(find.bySemanticsLabel('Order status: Ready'), findsOneWidget);

      status = 'collected';
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.byType(SfQrPanel), findsNothing);
      final done = repo.gets;
      await t.pump(const Duration(seconds: 60));
      expect(repo.gets, done, reason: 'collected: no more polling');
    });

    testWidgets('a failed poll keeps the order on screen', (t) async {
      var fail = false;
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async {
          if (fail) throw const ApiNetworkException();
          return orderOf('paid');
        });
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      fail = true;
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.text('#SF-7K3Q9P'), findsOneWidget);
      expect(find.byType(SfErrorState), findsNothing);
      expect(find.text('Could not refresh, retrying'), findsOneWidget);

      fail = false;
      await t.pump(const Duration(seconds: 15));
      await settle(t);
      expect(find.text('Could not refresh, retrying'), findsNothing);
    });

    testWidgets('stops while the app is paused, ticks again on resume', (
      t,
    ) async {
      final repo = await _pump(t, 'paid');
      setBackground(t, on: true);
      await t.pump(const Duration(seconds: 60));
      expect(repo.gets, 1);
      setBackground(t, on: false);
      await t.pump(const Duration(milliseconds: 10));
      expect(repo.gets, 2);
    });

    testWidgets('stops when another page covers it', (t) async {
      final on = ValueNotifier<bool>(true);
      final repo = FakeOrdersRepo()..onGet = ((id) async => orderOf('paid'));
      await pumpOrders(
        t,
        ValueListenableBuilder<bool>(
          valueListenable: on,
          builder: (context, v, _) =>
              TickerMode(enabled: v, child: const OrderDetailsScreen(id: 501)),
        ),
        repo,
      );
      on.value = false;
      await t.pump();
      await t.pump(const Duration(seconds: 60));
      expect(repo.gets, 1);
    });

    testWidgets('stops when the screen is disposed', (t) async {
      final repo = await _pump(t, 'paid');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 60));
      expect(repo.gets, 1);
    });
  });

  group('rating', () {
    Future<FakeOrdersRepo> pumpCollected(
      WidgetTester t, {
      Map<String, dynamic>? rating,
    }) async {
      final repo = FakeOrdersRepo()
        ..onGet = ((id) async => orderOf('collected', rating: rating));
      await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
      return repo;
    }

    testWidgets('not offered before collection', (t) async {
      await _pump(t, 'ready');
      expect(find.text('Save rating'), findsNothing);
      expect(find.byType(SfRatingInput), findsNothing);
    });

    testWidgets('Save is disabled until stars are chosen, then saves', (
      t,
    ) async {
      final repo = await pumpCollected(t);
      SfButton save() =>
          t.widget<SfButton>(find.widgetWithText(SfButton, 'Save rating'));
      expect(save().onPressed, isNull);

      await _tap(t, find.bySemanticsLabel('4 stars'));
      expect(save().onPressed, isNotNull);
      await t.enterText(find.byType(TextField), '  Sambal was great  ');
      await t.pump();
      expect(find.text('20/500'), findsOneWidget);
      repo.onGet = ((id) async => orderOf('collected', rating: ratingJson()));
      await _tap(t, find.text('Save rating'));
      expect(repo.rated, [(9001, 4, 'Sambal was great')]);

      expect(find.text('Save rating'), findsNothing);
      expect(find.text('Sambal was great'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('rating controls are named with the food', (t) async {
      final handle = t.ensureSemantics();
      await pumpCollected(t);
      expect(
        find.bySemanticsLabel('Rate Nasi Lemak Ayam, 0 of 5 stars'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'Comment for Nasi Lemak Ayam')),
        findsOneWidget,
      );
      final save = find.bySemanticsLabel('Save rating for Nasi Lemak Ayam');
      expect(
        t.getSemantics(save),
        matchesSemantics(
          label: 'Save rating for Nasi Lemak Ayam',
          hint: 'Choose a star rating first',
          isButton: true,
          hasEnabledState: true,
          hasTapAction: false,
        ),
      );
      await _tap(t, find.bySemanticsLabel('4 stars'));
      expect(t.getSemantics(save).hint, '');
      handle.dispose();
    });

    testWidgets('save announces and moves focus to Edit', (t) async {
      final handle = t.ensureSemantics();
      final sent = <Object?>[];
      t.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
        SystemChannels.accessibility,
        (m) async {
          sent.add(m);
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<
          Object?
        >(SystemChannels.accessibility, null),
      );
      final repo = await pumpCollected(t);
      await _tap(t, find.bySemanticsLabel('4 stars'));
      repo.onGet = ((id) async => orderOf('collected', rating: ratingJson()));
      await _tap(t, find.text('Save rating'));
      await t.pump();

      expect(
        sent.whereType<Map<Object?, Object?>>().map((m) => m['data']),
        contains(
          predicate<Object?>(
            (d) => '$d'.contains('Rating saved for Nasi Lemak Ayam'),
          ),
        ),
      );
      final edit = find.bySemanticsLabel('Edit rating for Nasi Lemak Ayam');
      expect(edit, findsOneWidget);
      final button = t.widget<TextButton>(
        find.descendant(
          of: find.widgetWithText(SfButton, 'Edit'),
          matching: find.byType(TextButton),
        ),
      );
      expect(button.focusNode!.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets('stars only sends no comment', (t) async {
      final repo = await pumpCollected(t);
      await _tap(t, find.bySemanticsLabel('5 stars'));
      await _tap(t, find.text('Save rating'));
      expect(repo.rated, [(9001, 5, null)]);
    });

    testWidgets('comment is limited to 500 characters', (t) async {
      await pumpCollected(t);
      await t.enterText(find.byType(TextField), 'x' * 600);
      await t.pump();
      expect(find.text('500/500'), findsOneWidget);
    });

    testWidgets('a double tap saves once and shows loading', (t) async {
      final gate = Completer<ItemRating>();
      final repo = await pumpCollected(t);
      repo.onRate = ((a, b, c) => gate.future);
      await _tap(t, find.bySemanticsLabel('3 stars'));
      await t.tap(find.text('Save rating'));
      await t.pump();
      await t.tap(find.text('Save rating'), warnIfMissed: false);
      await t.pump();
      expect(repo.rated, hasLength(1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete(ItemRating.fromJson(ratingJson(stars: 3)));
      await settle(t);
    });

    testWidgets('a saved rating shows stars and comment; Edit prefills', (
      t,
    ) async {
      final repo = await pumpCollected(t, rating: ratingJson());
      expect(find.text('Sambal was great'), findsOneWidget);
      expect(find.text('Save rating'), findsNothing);

      await _tap(t, find.text('Edit'));
      expect(find.text('Save rating'), findsOneWidget);
      final field = t.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, 'Sambal was great');
      expect(
        t.widget<SfRatingInput>(find.byType(SfRatingInput)).value,
        4,
      );

      await _tap(t, find.bySemanticsLabel('2 stars'));
      await _tap(t, find.text('Save rating'));
      expect(repo.rated, [(9001, 2, 'Sambal was great')]);
    });

    for (final (name, error, copy) in [
      (
        'order_not_collected',
        const ApiValidationException('x', code: 'order_not_collected'),
        'You can rate items once the order is collected.',
      ),
      (
        'validation',
        const ApiValidationException(
          'x',
          fieldErrors: {
            'stars': ['bad'],
          },
        ),
        'Pick 1 to 5 stars and keep your comment under 500 characters.',
      ),
      (
        'network',
        const ApiNetworkException(),
        'Could not reach the server. Check your connection and try again.',
      ),
    ]) {
      testWidgets('$name error shows inline and keeps the input', (t) async {
        final repo = await pumpCollected(t);
        repo.onRate = ((a, b, c) async => throw error);
        await _tap(t, find.bySemanticsLabel('4 stars'));
        await t.enterText(find.byType(TextField), 'keep me');
        await _tap(t, find.text('Save rating'));
        expect(find.text(copy), findsOneWidget);
        expect(find.byType(SfInlineBanner), findsOneWidget);
        expect(find.text('keep me'), findsOneWidget);
        expect(
          t.widget<SfButton>(find.widgetWithText(SfButton, 'Save rating')).onPressed,
          isNotNull,
          reason: 'can retry',
        );
      });
    }
  });

  testWidgets('the rating input stays on one line group at 2.0x', (t) async {
    final repo = FakeOrdersRepo()
      ..onGet = ((id) async => orderOf('collected'));
    await pumpOrders(
      t,
      const OrderDetailsScreen(id: 501),
      repo,
      textScale: 2,
    );
    expect(t.takeException(), isNull);
  });
}
