import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfDelta',
    () => const Column(
      children: [
        SfDelta(text: '+12% vs previous 30 days', tone: SfDeltaTone.up),
        SfDelta(text: '-8% vs yesterday', tone: SfDeltaTone.down),
        SfDelta(text: 'No change', tone: SfDeltaTone.flat),
        SfDelta(text: 'New', tone: SfDeltaTone.fresh),
      ],
    ),
  );

  testWidgets('each tone has its own arrow and the text', (tester) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          SfDelta(text: '+12% vs yesterday', tone: SfDeltaTone.up),
          SfDelta(text: '-8% vs yesterday', tone: SfDeltaTone.down),
        ],
      ),
    );
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
    expect(find.text('+12% vs yesterday'), findsOneWidget);
    expect(find.text('-8% vs yesterday'), findsOneWidget);
    expect({
      for (final t in SfDeltaTone.values) SfDelta.iconFor(t),
    }, hasLength(SfDeltaTone.values.length));
  });

  testWidgets('screen readers hear the direction in words', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const SfDelta(text: '-8% vs yesterday', tone: SfDeltaTone.down),
    );
    expect(find.bySemanticsLabel('Down, -8% vs yesterday'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('colour is not the signal: text keeps the secondary colour', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SfDelta(text: '-8% vs yesterday', tone: SfDeltaTone.down),
    );
    final t = tester.widget<Text>(find.text('-8% vs yesterday'));
    expect(
      t.style?.color,
      isNot(Theme.of(tester.element(find.byType(SfDelta))).colorScheme.error),
    );
  });
}
