import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  for (final (label, mode, scale) in [
    ('light', ThemeMode.light, 1.0),
    ('dark', ThemeMode.dark, 1.0),
    ('text scale 1.3', ThemeMode.dark, 1.3),
  ]) {
    testWidgets('SfErrorState renders in $label', (tester) async {
      await pumpApp(
        tester,
        SfErrorState(
          message: 'We could not load the menu. Check your connection.',
          onRetry: () {},
        ),
        themeMode: mode,
        textScale: scale,
        scrollable: false,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('retry fires and is >= 48dp', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      SfErrorState(message: 'Oops', onRetry: () => taps++),
      scrollable: false,
    );
    expect(find.text('Oops'), findsOneWidget);
    expectMinTarget(tester, find.byType(FilledButton));
    await tester.tap(find.text('Try again'));
    expect(taps, 1);
  });

  testWidgets('no retry button without onRetry', (tester) async {
    await pumpApp(
      tester,
      const SfErrorState(message: 'Oops'),
      scrollable: false,
    );
    expect(find.byType(SfButton), findsNothing);
  });
}
