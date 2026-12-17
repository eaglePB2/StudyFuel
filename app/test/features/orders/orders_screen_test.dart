import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/orders_screen.dart';

import '../../support/browse_harness.dart';
import '../../support/orders_fixtures.dart';
import '../../support/orders_harness.dart';

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.tap(f);
  await settle(t);
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('loading shows a labelled skeleton, then the cards', (t) async {
    final gate = Completer<void>();
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async {
        await gate.future;
        return orderPage([1, 2]);
      };
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(find.bySemanticsLabel('Loading orders'), findsOneWidget);
    expect(find.byType(SfOrderCard), findsNothing);

    gate.complete();
    await settle(t);
    expect(find.byType(SfOrderCard), findsNWidgets(2));
    expect(find.text('#SF-7K3Q9P'), findsNWidgets(2));
    expect(find.text('Orders'), findsOneWidget);
  });

  testWidgets('active rows say when the order is ready; history, when '
      'it was collected', (t) async {
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async => s == OrdersScope.active
          ? orderPage([1])
          : orderPage(
              [2],
              status: 'collected',
              collectedAt: '2026-12-01T09:40:00+08:00',
            );
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(find.textContaining('Ready around'), findsOneWidget);

    await _tap(t, find.text('History'));
    expect(repo.lists.last.$1, OrdersScope.history);
    expect(find.textContaining('Collected '), findsWidgets);
    expect(find.textContaining('Ready around'), findsNothing);

    await _tap(t, find.text('Active'));
    expect(find.textContaining('Ready around'), findsOneWidget);
  });

  testWidgets('a refunded order sits in History with a Refunded badge', (
    t,
  ) async {
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async => s == OrdersScope.active
          ? orderPage(const [])
          : PagedResult(
              items: [
                OrderSummary.fromJson({
                  ...orderSummaryJson(status: 'refunded'),
                  'refund': {
                    'at': '2026-12-02T10:00:00+08:00',
                    'reason': 'Stall closed',
                  },
                }),
              ],
              currentPage: 1,
              lastPage: 1,
              perPage: 15,
              total: 1,
            );
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(find.byType(SfOrderCard), findsNothing);
    await _tap(t, find.text('History'));
    expect(find.text('Refunded'), findsOneWidget);
    expect(find.byIcon(Icons.undo), findsOneWidget);
    expect(find.textContaining('Refunded '), findsOneWidget);
  });

  testWidgets('empty active: message and Browse menu action', (t) async {
    final router = await pumpOrders(t, const OrdersScreen(), FakeOrdersRepo());
    expect(find.text('No active orders'), findsOneWidget);
    await _tap(t, find.text('Browse menu'));
    expect(topPath(router), '/student/menu');
  });

  testWidgets('empty history', (t) async {
    await pumpOrders(t, const OrdersScreen(), FakeOrdersRepo());
    await _tap(t, find.text('History'));
    expect(find.text('No past orders yet'), findsOneWidget);
    expect(find.text('Browse menu'), findsNothing);
  });

  testWidgets('error shows mapped copy; Try again recovers', (t) async {
    var fail = true;
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async {
        if (fail) throw const ApiNetworkException();
        return orderPage([1]);
      };
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(find.byType(SfErrorState), findsOneWidget);
    expect(
      find.text('Could not reach the server. Check your connection and try '
          'again.'),
      findsOneWidget,
    );
    fail = false;
    await _tap(t, find.text('Try again'));
    expect(find.byType(SfOrderCard), findsOneWidget);
  });

  testWidgets('scrolling near the end loads the next page', (t) async {
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async => p == 1
          ? orderPage([for (var i = 1; i <= 8; i++) i], last: 2)
          : orderPage([9], current: 2, last: 2);
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(repo.lists, [(OrdersScope.active, 1)]);

    await t.fling(find.byType(ListView), const Offset(0, -3000), 3000);
    await settle(t);
    expect(repo.lists, [(OrdersScope.active, 1), (OrdersScope.active, 2)]);
    await t.fling(find.byType(ListView), const Offset(0, -3000), 3000);
    await settle(t);
    expect(repo.lists, hasLength(2), reason: 'no page 3');
  });

  testWidgets('pull to refresh reloads the list', (t) async {
    final repo = FakeOrdersRepo()..onList = (s, p) async => orderPage([1]);
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(repo.lists, hasLength(1));
    await t.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await t.pump(const Duration(seconds: 1));
    await settle(t);
    expect(repo.lists, hasLength(2));
  });

  testWidgets('tapping a card opens the order', (t) async {
    final repo = FakeOrdersRepo()
      ..onList = ((s, p) async => orderPage([501]))
      ..onGet = ((id) async => orderOf('ready'));
    final router = await pumpOrders(t, const OrdersScreen(), repo);
    await _tap(t, find.byType(SfOrderCard));
    expect(topPath(router), '/student/orders/501');
    expect(repo.gets, 1);
  });

  testWidgets('pill stays centred and the skeleton is visible while loading', (
    t,
  ) async {
    final gate = Completer<void>();
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async {
        await gate.future;
        return orderPage(const []);
      };
    await pumpOrders(t, const OrdersScreen(), repo);
    final pill = find.byType(SegmentedButton<OrdersScope>);
    final screen = t.getCenter(find.byType(OrdersScreen)).dx;
    expect(t.getCenter(pill).dx, closeTo(screen, 1));
    expect(t.getSize(find.byType(SfSkeleton).first).width, greaterThan(100));
    gate.complete();
    await settle(t);
    expect(t.getCenter(pill).dx, closeTo(screen, 1));
  });

  group('segmented button', () {
    testWidgets('is at least 48dp tall and switches the list', (t) async {
      await pumpOrders(t, const OrdersScreen(), FakeOrdersRepo());
      final h = t.getSize(find.byType(SegmentedButton<OrdersScope>)).height;
      expect(h, greaterThanOrEqualTo(48));
      final seg = t.widget<SegmentedButton<OrdersScope>>(
        find.byType(SegmentedButton<OrdersScope>),
      );
      expect(seg.selected, {OrdersScope.active});
      await _tap(t, find.text('History'));
      expect(
        t
            .widget<SegmentedButton<OrdersScope>>(
              find.byType(SegmentedButton<OrdersScope>),
            )
            .selected,
        {OrdersScope.history},
      );
    });
  });

  group('polling', () {
    late FakeOrdersRepo repo;
    final visible = ValueNotifier<bool>(true);

    Future<void> pumpTab(WidgetTester t) async {
      visible.value = true;
      repo = FakeOrdersRepo()..onList = (s, p) async => orderPage([1]);
      await pumpOrders(
        t,
        ValueListenableBuilder<bool>(
          valueListenable: visible,
          builder: (context, on, _) =>
              TickerMode(enabled: on, child: const OrdersScreen()),
        ),
        repo,
      );
    }

    int active() => repo.lists.where((l) => l.$1 == OrdersScope.active).length;

    testWidgets('refreshes the active list every 30 s', (t) async {
      await pumpTab(t);
      expect(active(), 1);
      await t.pump(const Duration(seconds: 29));
      expect(active(), 1);
      await t.pump(const Duration(seconds: 1));
      expect(active(), 2);
      await t.pump(const Duration(seconds: 30));
      expect(active(), 3);
      expect(find.byType(SfOrderCard), findsOneWidget, reason: 'silent');
    });

    testWidgets('a failed poll shows the offline cue; a good poll clears it', (
      t,
    ) async {
      await pumpTab(t);
      expect(find.text('Offline, retrying'), findsNothing);
      repo.onList = (s, p) async => throw const ApiNetworkException();
      await t.pump(const Duration(seconds: 30));
      await settle(t);
      expect(find.text('Offline, retrying'), findsOneWidget);
      expect(find.byType(SfOrderCard), findsOneWidget, reason: 'rows stay');

      repo.onList = (s, p) async => orderPage([1]);
      await t.pump(const Duration(seconds: 30));
      await settle(t);
      expect(find.text('Offline, retrying'), findsNothing);
    });

    testWidgets('stops while the tab is hidden, resumes with a refresh', (
      t,
    ) async {
      await pumpTab(t);
      visible.value = false;
      await t.pump();
      await t.pump(const Duration(seconds: 90));
      expect(active(), 1);

      visible.value = true;
      await t.pump();
      await t.pump(const Duration(milliseconds: 10));
      expect(active(), 2, reason: 'refresh on return');
      await t.pump(const Duration(seconds: 30));
      expect(active(), 3);
    });

    testWidgets('stops on History and while the app is paused', (t) async {
      await pumpTab(t);
      await _tap(t, find.text('History'));
      final before = active();
      await t.pump(const Duration(seconds: 90));
      expect(active(), before);

      await _tap(t, find.text('Active'));
      final resumed = active();
      setBackground(t, on: true);
      await t.pump(const Duration(seconds: 90));
      expect(active(), resumed);
      setBackground(t, on: false);
      await t.pump(const Duration(milliseconds: 10));
      expect(active(), resumed + 1);
    });

    testWidgets('stops when the screen is disposed', (t) async {
      await pumpTab(t);
      await t.pumpWidget(const SizedBox());
      final before = active();
      await t.pump(const Duration(seconds: 90));
      expect(active(), before);
    });
  });
}
