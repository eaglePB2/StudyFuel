import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix('SfSearchBar', () => const SfSearchBar());

  testWidgets('typing reports changes and clear button resets', (tester) async {
    final values = <String>[];
    await pumpApp(tester, SfSearchBar(onChanged: values.add));
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.enterText(find.byType(TextField), 'rice');
    await tester.pump();
    expect(values, ['rice']);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expectMinTarget(tester, find.byType(IconButton));
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(values.last, '');
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('submit fires', (tester) async {
    String? submitted;
    await pumpApp(tester, SfSearchBar(onSubmitted: (s) => submitted = s));
    await tester.enterText(find.byType(TextField), 'tea');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 'tea');
  });

  testWidgets('read-only entry point fires onTap and is >= 48dp tall', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(tester, SfSearchBar(readOnly: true, onTap: () => taps++));
    expect(
      tester.getSize(find.byType(SearchBar)).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byType(SearchBar));
    expect(taps, 1);
  });

  testWidgets('swapping to an external controller keeps working', (
    tester,
  ) async {
    final external = TextEditingController(text: 'ext');
    addTearDown(external.dispose);
    Future<void> pump(TextEditingController? c) =>
        pumpApp(tester, SfSearchBar(controller: c));
    await pump(null);
    await tester.enterText(find.byType(TextField), 'own');
    await pump(external);
    expect(tester.takeException(), isNull);
    expect(find.text('ext'), findsOneWidget);
    external.text = 'changed';
    await tester.pump();
    expect(find.text('changed'), findsOneWidget);
  });

  group('inputFormatters', () {
    Future<List<String>> pumpLimited(
      WidgetTester tester, {
      TextEditingController? controller,
    }) async {
      final values = <String>[];
      await pumpApp(
        tester,
        SfSearchBar(
          controller: controller,
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          onChanged: values.add,
        ),
      );
      return values;
    }

    String text(WidgetTester t) =>
        t.widget<TextField>(find.byType(TextField)).controller!.text;

    testWidgets('type 100, Clear, paste 150 keeps 100 of the NEW text', (
      tester,
    ) async {
      final values = await pumpLimited(tester);
      await tester.enterText(find.byType(TextField), 'a' * 100);
      await tester.pump();
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(text(tester), '');
      values.clear();
      await tester.enterText(find.byType(TextField), 'b' * 150);
      await tester.pump();
      expect(text(tester), 'b' * 100);
      expect(values, ['b' * 100]);
    });

    testWidgets('external controller cleared in code, then paste works', (
      tester,
    ) async {
      final c = TextEditingController();
      addTearDown(c.dispose);
      final values = await pumpLimited(tester, controller: c);
      await tester.enterText(find.byType(TextField), 'a' * 100);
      await tester.pump();
      c.clear();
      await tester.pump();
      values.clear();
      await tester.enterText(find.byType(TextField), 'b' * 150);
      await tester.pump();
      expect(c.text, 'b' * 100);
      expect(values, ['b' * 100]);
      // Programmatic over-long text never exceeds the cap, without a loop.
      c.text = 'c' * 150;
      await tester.pump();
      expect(c.text.length, lessThanOrEqualTo(100));
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not rewrite while an IME composition is active', (
      tester,
    ) async {
      final c = TextEditingController();
      addTearDown(c.dispose);
      await pumpLimited(tester, controller: c);
      c.value = TextEditingValue(
        text: 'd' * 120,
        composing: const TextRange(start: 110, end: 120),
      );
      await tester.pump();
      expect(c.text.length, 120);
    });
  });
}
