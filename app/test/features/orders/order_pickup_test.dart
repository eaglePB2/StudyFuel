import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/order_details_screen.dart';
import 'package:studyfuel/features/orders/orders_screen.dart';

import '../../support/browse_harness.dart';
import '../../support/orders_fixtures.dart';
import '../../support/orders_harness.dart';

// Local wall-clock ISO (no offset) so the test does not depend on the zone.
final _slot = DateTime(2026, 12, 13, 12, 30).toIso8601String();

void main() {
  testWidgets('list: a slotted order says Pickup at, ASAP keeps Ready around', (
    t,
  ) async {
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async => s == OrdersScope.active
          ? orderPage([1], pickupAt: _slot)
          : orderPage(const []);
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(find.text('Pickup at 12:30'), findsOneWidget);
    expect(find.textContaining('Ready around'), findsNothing);
  });

  testWidgets('list: an ASAP order is unchanged', (t) async {
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async =>
          s == OrdersScope.active ? orderPage([1]) : orderPage(const []);
    await pumpOrders(t, const OrdersScreen(), repo);
    expect(find.textContaining('Ready around'), findsOneWidget);
    expect(find.textContaining('Pickup at'), findsNothing);
  });

  testWidgets('details: a slotted order says Pickup at, not Ready around', (
    t,
  ) async {
    final repo = FakeOrdersRepo()
      ..onGet = (id) async => orderOf('paid', pickupAt: _slot);
    await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
    expect(find.text('Pickup at 12:30'), findsOneWidget);
    expect(find.textContaining('Ready around'), findsNothing);
  });

  testWidgets('details: an ASAP order is unchanged', (t) async {
    final repo = FakeOrdersRepo()..onGet = (id) async => orderOf('paid');
    await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
    expect(find.textContaining('Ready around'), findsOneWidget);
    expect(find.textContaining('Pickup at'), findsNothing);
  });

  testWidgets('details: a refunded slotted order shows no pickup time', (
    t,
  ) async {
    final repo = FakeOrdersRepo()
      ..onGet = (id) async => Order.fromJson({
        ...orderDetailJson(status: 'refunded', pickupAt: _slot),
        'refund': {'at': '2026-12-13T10:00:00+08:00', 'reason': 'Closed'},
      });
    await pumpOrders(t, const OrderDetailsScreen(id: 501), repo, size: tall);
    expect(find.textContaining('Pickup at'), findsNothing);
    expect(find.textContaining('Ready around'), findsNothing);
  });

  testWidgets('list: a refunded slotted order says Refunded', (t) async {
    final repo = FakeOrdersRepo()
      ..onList = (s, p) async => s == OrdersScope.history
          ? PagedResult(
              items: [
                OrderSummary.fromJson({
                  ...orderSummaryJson(status: 'refunded', pickupAt: _slot),
                  'refund': {'at': '2026-12-13T10:00:00+08:00'},
                }),
              ],
              currentPage: 1,
              lastPage: 1,
              perPage: 15,
              total: 1,
            )
          : orderPage(const []);
    await pumpOrders(t, const OrdersScreen(), repo);
    await t.tap(find.text('History'));
    await settle(t);
    expect(find.textContaining('Refunded'), findsWidgets);
    expect(find.textContaining('Pickup at'), findsNothing);
  });
}
