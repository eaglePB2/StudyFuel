import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

Widget _tile({String value = 'RM 1,845.00'}) => SfStatTile(
  label: 'Revenue',
  value: value,
  delta: const SfDelta(text: '+12% vs previous 30 days', tone: SfDeltaTone.up),
);

void main() {
  renderMatrix('SfStatTile', _tile);

  testWidgets('label, value and delta', (tester) async {
    await pumpApp(tester, _tile());
    expect(find.text('Revenue'), findsOneWidget);
    expect(find.text('RM 1,845.00'), findsOneWidget);
    expect(find.text('+12% vs previous 30 days'), findsOneWidget);
  });

  testWidgets('no delta line when none is given', (tester) async {
    await pumpApp(tester, const SfStatTile(label: 'Orders', value: '214'));
    expect(find.byType(SfDelta), findsNothing);
  });

  testWidgets('a long value shrinks at 360dp and 1.3x text, no overflow', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Row(
        children: [
          Expanded(child: _tile(value: 'RM 123,456.78')),
          const SizedBox(width: 8),
          Expanded(child: _tile(value: 'RM 123,456.78')),
        ],
      ),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('one screen-reader node reads label, value and delta', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _tile());
    final label = tester.getSemantics(find.text('Revenue')).label;
    expect(label, contains('Revenue'));
    expect(label, contains('RM 1,845.00'));
    expect(label, contains('+12%'));
    handle.dispose();
  });
}
