import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';

Future<List<String>> _pump(
  WidgetTester tester, {
  int quantity = 2,
  double textScale = 1.0,
}) async {
  final log = <String>[];
  await pumpApp(
    tester,
    SfCartLine(
      name: 'Sample Chicken Rice',
      unitPriceSen: 850,
      quantity: quantity,
      onQuantityChanged: (q) => log.add('qty $q'),
      onRemove: () => log.add('remove'),
    ),
    textScale: textScale,
  );
  return log;
}

void main() {
  testWidgets('shows name, unit price and line total', (tester) async {
    await _pump(tester);
    expect(find.text('Sample Chicken Rice'), findsOneWidget);
    expect(find.text('RM 8.50 each'), findsOneWidget);
    expect(find.text('RM 17.00'), findsOneWidget);
  });

  testWidgets('stepper reports the new quantity, 0 from 1', (tester) async {
    final log = await _pump(tester, quantity: 1);
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.remove));
    expect(log, ['qty 2', 'qty 0']);
  });

  testWidgets('the remove button has a tooltip and a 48dp target', (
    tester,
  ) async {
    final log = await _pump(tester);
    final button = find.byTooltip('Remove Sample Chicken Rice');
    expect(button, findsOneWidget);
    expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(button);
    expect(log, ['remove']);
  });

  testWidgets('does not overflow at 2.0x text', (tester) async {
    await _pump(tester, textScale: 2.0);
    expect(tester.takeException(), isNull);
  });
}
