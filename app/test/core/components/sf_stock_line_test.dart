import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfStockLine',
    () => const Column(
      children: [
        SfStockLine(stock: 12, low: false),
        SfStockLine(stock: 3, low: true),
        SfStockLine(stock: 0, low: true),
      ],
    ),
  );

  testWidgets('plenty: "12 left", no badge', (t) async {
    await pumpApp(t, const SfStockLine(stock: 12, low: false));
    expect(find.text('12 left'), findsOneWidget);
    expect(find.text('Low'), findsNothing);
  });

  testWidgets('low: "3 left" plus a Low badge with an icon', (t) async {
    await pumpApp(t, const SfStockLine(stock: 3, low: true));
    expect(find.text('3 left'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('zero: "Sold out" with an icon, never "0 left"', (t) async {
    await pumpApp(t, const SfStockLine(stock: 0, low: true));
    expect(find.text('Sold out'), findsOneWidget);
    expect(find.byIcon(Icons.block), findsOneWidget);
    expect(find.text('0 left'), findsNothing);
    expect(find.text('Low'), findsNothing);
  });

  test('spoken text for screen readers', () {
    expect(SfStockLine.spoken(12, low: false), '12 left');
    expect(SfStockLine.spoken(3, low: true), '3 left, low stock');
    expect(SfStockLine.spoken(0, low: true), 'sold out');
  });

  testWidgets('survives 2.0x text in a narrow slot', (t) async {
    await pumpApp(
      t,
      const SizedBox(width: 110, child: SfStockLine(stock: 3, low: true)),
      textScale: 2.0,
    );
    expect(t.takeException(), isNull);
  });
}
