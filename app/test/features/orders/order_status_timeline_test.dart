import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/order_status_timeline.dart';

import '../../support/orders_fixtures.dart';

Future<void> _pump(WidgetTester t, OrderStatus s) => t.pumpWidget(
  MaterialApp(
    theme: SfTheme.light(),
    home: Scaffold(
      body: OrderStatusTimeline(
        status: s,
        times: Order.fromJson(orderDetailJson()).statusTimes,
      ),
    ),
  ),
);

void main() {
  testWidgets('a non-fulfilment status reaches no step', (t) async {
    await _pump(t, OrderStatus.cancelled);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(find.text('Not yet'), findsNWidgets(4));
  });

  testWidgets('preparing reaches paid and preparing only', (t) async {
    await _pump(t, OrderStatus.preparing);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });
}
