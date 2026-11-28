import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/demo/demo_data.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

SfOrderCard _card(DemoOrder o, {VoidCallback? onTap, OrderStatus? status}) =>
    SfOrderCard(
      orderCode: o.code,
      merchantName: o.merchantName,
      itemsSummary: o.itemsSummary,
      totalSen: o.totalSen,
      status: status ?? o.status,
      timeLabel: o.timeLabel,
      onTap: onTap,
    );

void main() {
  renderMatrix(
    'SfOrderCard',
    () => Column(
      children: [
        for (final s in OrderStatus.values)
          _card(DemoData.orders.first, status: s),
      ],
    ),
  );

  testWidgets('shows code, merchant, items, total, status and time', (
    tester,
  ) async {
    await pumpApp(tester, _card(DemoData.orders.first));
    expect(find.text('#DEMO-1042'), findsOneWidget);
    expect(find.text('Demo Stall A'), findsOneWidget);
    expect(find.textContaining('Sample Chicken Rice'), findsOneWidget);
    expect(find.text('RM 15.50'), findsOneWidget);
    expect(find.byType(SfStatusBadge), findsOneWidget);
    expect(find.text('Today, 12:30 PM'), findsOneWidget);
    final code = tester.widget<Text>(find.text('#DEMO-1042'));
    expect(
      code.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  testWidgets('ready is emphasised with a status-coloured border', (
    tester,
  ) async {
    Future<ShapeBorder?> shapeFor(OrderStatus s) async {
      await pumpApp(tester, _card(DemoData.orders.first, status: s));
      return tester.widget<Card>(find.byType(Card)).shape;
    }

    final ready = await shapeFor(OrderStatus.ready) as RoundedRectangleBorder;
    expect(ready.side.width, greaterThanOrEqualTo(3));
    expect(ready.side.color, SfColors.light.ready.bg);
    final other =
        await shapeFor(OrderStatus.preparing) as RoundedRectangleBorder;
    expect(other.side.width, 0);
  });

  testWidgets('tap fires and target >= 48dp', (tester) async {
    var taps = 0;
    await pumpApp(tester, _card(DemoData.orders.first, onTap: () => taps++));
    expectMinTarget(tester, find.byType(InkWell));
    await tester.tap(find.text('#DEMO-1042'));
    expect(taps, 1);
  });
}
