import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfQuantityStepper',
    () => SfQuantityStepper(value: 12, onChanged: (_) {}),
  );

  testWidgets('plus and minus fire with new value; targets >= 48dp', (
    tester,
  ) async {
    final values = <int>[];
    await pumpApp(tester, SfQuantityStepper(value: 2, onChanged: values.add));
    expectMinTarget(tester, find.widgetWithIcon(IconButton, Icons.add));
    expectMinTarget(tester, find.widgetWithIcon(IconButton, Icons.remove));
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.remove));
    expect(values, [3, 1]);
  });

  testWidgets('minus disabled at min, plus disabled at max', (tester) async {
    var calls = 0;
    await pumpApp(
      tester,
      SfQuantityStepper(value: 1, min: 1, max: 1, onChanged: (_) => calls++),
    );
    await tester.tap(find.byIcon(Icons.add), warnIfMissed: false);
    await tester.tap(find.byIcon(Icons.remove), warnIfMissed: false);
    expect(calls, 0);
    for (final i in [Icons.add, Icons.remove]) {
      expect(
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, i)).onPressed,
        isNull,
      );
    }
  });

  testWidgets('null onChanged disables both', (tester) async {
    await pumpApp(tester, const SfQuantityStepper(value: 3, onChanged: null));
    for (final i in [Icons.add, Icons.remove]) {
      expect(
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, i)).onPressed,
        isNull,
      );
    }
  });

  testWidgets('semantics expose label and value', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      SfQuantityStepper(value: 4, itemLabel: 'Tea', onChanged: (_) {}),
    );
    expect(find.bySemanticsLabel('Quantity of Tea'), findsOneWidget);
    expect(find.byTooltip('Increase quantity of Tea'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('value uses tabular figures', (tester) async {
    await pumpApp(tester, SfQuantityStepper(value: 7, onChanged: (_) {}));
    final t = tester.widget<Text>(find.text('7'));
    expect(t.style?.fontFeatures, contains(const FontFeature.tabularFigures()));
  });
}
