import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_app.dart';

/// Registers 3 tests: [build] renders in light, in dark and at text scale 1.3
/// (dark) without throwing (e.g. overflow) and without a null exception.
void renderMatrix(String name, Widget Function() build) {
  for (final (label, mode, scale) in [
    ('light', ThemeMode.light, 1.0),
    ('dark', ThemeMode.dark, 1.0),
    ('text scale 1.3', ThemeMode.dark, 1.3),
  ]) {
    testWidgets('$name renders in $label', (tester) async {
      await pumpApp(tester, build(), themeMode: mode, textScale: scale);
      expect(tester.takeException(), isNull);
    });
  }
}

/// Asserts [finder]'s widget is at least 48x48.
void expectMinTarget(WidgetTester tester, Finder finder) {
  final size = tester.getSize(finder);
  expect(size.width, greaterThanOrEqualTo(48));
  expect(size.height, greaterThanOrEqualTo(48));
}
