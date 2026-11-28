import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfPrice',
    () => const Column(
      children: [SfPrice(sen: 1250), SfPrice(sen: 590, originalSen: 720)],
    ),
  );

  test('format uses integer minor units', () {
    expect(SfPrice.format(1250), 'RM 12.50');
    expect(SfPrice.format(5), 'RM 0.05');
    expect(SfPrice.format(0), 'RM 0.00');
    expect(SfPrice.format(100000), 'RM 1000.00');
    expect(SfPrice.format(-105), '-RM 1.05');
  });

  testWidgets('shows price and struck-through original', (tester) async {
    await pumpApp(tester, const SfPrice(sen: 590, originalSen: 720));
    expect(find.text('RM 5.90'), findsOneWidget);
    final original = tester.widget<Text>(find.text('RM 7.20'));
    expect(original.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('uses tabular figures', (tester) async {
    await pumpApp(tester, const SfPrice(sen: 1250));
    final t = tester.widget<Text>(find.text('RM 12.50'));
    expect(t.style?.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('semantics describe the discount', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfPrice(sen: 590, originalSen: 720));
    expect(find.bySemanticsLabel('RM 5.90, was RM 7.20'), findsOneWidget);
    handle.dispose();
  });
}
