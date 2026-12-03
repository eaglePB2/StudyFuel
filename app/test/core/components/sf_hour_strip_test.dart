import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

final _counts = [for (var h = 0; h < 24; h++) h == 12 ? 61 : h];

Widget _strip() =>
    SfHourStrip(counts: _counts, label: 'Busiest 12:00–13:00', highlight: 12);

void main() {
  renderMatrix('SfHourStrip', _strip);

  testWidgets('label and 24 bars; only the highlight is primary', (
    tester,
  ) async {
    await pumpApp(tester, _strip());
    expect(find.text('Busiest 12:00–13:00'), findsOneWidget);
    final bars = tester
        .widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(SfHourStrip),
            matching: find.byType(ColoredBox),
          ),
        )
        .toList();
    expect(bars, hasLength(24));
    final primary = Theme.of(tester.element(find.byType(SfHourStrip)))
        .colorScheme
        .primary;
    expect(bars.where((b) => b.color == primary), hasLength(1));
    expect(bars[12].color, primary);
  });

  testWidgets('screen readers hear the label once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _strip());
    expect(find.bySemanticsLabel('Busiest 12:00–13:00'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('all-zero counts do not throw', (tester) async {
    await pumpApp(tester, SfHourStrip(counts: List.filled(24, 0), label: 'x'));
    expect(tester.takeException(), isNull);
  });
}
