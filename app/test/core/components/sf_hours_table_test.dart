import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

const _rows = [
  SfHoursRow(day: 'Mon', hours: '08:00–17:00', breakHours: 'Break 13:00–14:00'),
  SfHoursRow(day: 'Tue', hours: '08:00–17:00'),
];

void main() {
  renderMatrix('SfHoursTable', () => const SfHoursTable(rows: _rows));

  testWidgets('shows a row per day and the break only when given', (
    tester,
  ) async {
    await pumpApp(tester, const SfHoursTable(rows: _rows));
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Tue'), findsOneWidget);
    expect(find.text('08:00–17:00'), findsNWidgets(2));
    expect(find.text('Break 13:00–14:00'), findsOneWidget);
  });

  testWidgets('empty rows render nothing', (tester) async {
    await pumpApp(tester, const SfHoursTable(rows: []));
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('each row is one semantics node', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfHoursTable(rows: _rows));
    expect(
      tester.getSemantics(find.text('Mon')),
      matchesSemantics(label: 'Mon\n08:00–17:00\nBreak 13:00–14:00'),
    );
    expect(
      tester.getSemantics(find.text('Tue')),
      matchesSemantics(label: 'Tue\n08:00–17:00'),
    );
    handle.dispose();
  });

  testWidgets('day column grows with text at 2.0x, hours stay visible', (
    tester,
  ) async {
    await pumpApp(tester, const SfHoursTable(rows: _rows));
    final normal = tester.getSize(find.text('Mon')).width;
    await pumpApp(tester, const SfHoursTable(rows: _rows), textScale: 2.0);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('Mon')).width, greaterThan(normal));
    expect(find.text('Break 13:00–14:00'), findsOneWidget);
  });
}
