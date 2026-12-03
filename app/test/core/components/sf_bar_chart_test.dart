import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

List<SfBar> _bars(int n) => [
  for (var i = 0; i < n; i++)
    SfBar(
      value: i * 10.0,
      label: i % 3 == 0 ? '$i' : null,
      tooltip: 'bar $i\nRM $i.00 · $i orders',
    ),
];

Widget _chart(int n) => SfBarChart(bars: _bars(n), summary: 'Revenue RM 1.00.');

void main() {
  for (final n in [7, 24, 30]) {
    renderMatrix('SfBarChart $n bars', () => _chart(n));
  }

  testWidgets('draws one rod per bar in the primary colour', (tester) async {
    await pumpApp(tester, _chart(24));
    final data = tester.widget<BarChart>(find.byType(BarChart)).data;
    expect(data.barGroups, hasLength(24));
    final primary = Theme.of(tester.element(find.byType(BarChart)))
        .colorScheme
        .primary;
    expect(
      data.barGroups.every((g) => g.barRods.single.color == primary),
      isTrue,
    );
    expect(data.barGroups[5].barRods.single.toY, 50);
  });

  testWidgets('only labelled bars get an axis label', (tester) async {
    await pumpApp(tester, _chart(7));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('touch tooltip shows the bar text', (tester) async {
    await pumpApp(tester, _chart(7));
    final data = tester.widget<BarChart>(find.byType(BarChart)).data;
    final item = data.barTouchData.touchTooltipData.getTooltipItem(
      data.barGroups[2],
      2,
      data.barGroups[2].barRods.single,
      0,
    );
    expect(item!.text, 'bar 2\nRM 2.00 · 2 orders');
  });

  testWidgets('screen readers get the summary, not the bars', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _chart(7));
    expect(find.bySemanticsLabel('Revenue RM 1.00.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('all-zero bars still draw (no divide by zero)', (tester) async {
    await pumpApp(
      tester,
      const SfBarChart(
        bars: [
          SfBar(value: 0, tooltip: 't'),
          SfBar(value: 0, tooltip: 't'),
        ],
        summary: 's',
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
