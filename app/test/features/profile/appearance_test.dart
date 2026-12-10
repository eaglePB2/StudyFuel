import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/profile/providers/theme_mode_notifier.dart';

import '../../support/cart_support.dart';
import '../../support/profile_harness.dart';

ThemeMode _appMode(WidgetTester t) =>
    t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

void main() {
  for (final (label, mode) in [
    ('System default', ThemeMode.system),
    ('Light', ThemeMode.light),
    ('Dark', ThemeMode.dark),
  ]) {
    testWidgets('choosing "$label" persists, applies live and closes', (t) async {
      // Start from the opposite of the choice so it must change.
      final start = mode == ThemeMode.dark ? 'light' : 'dark';
      await pumpProfile(t, FakeProfileRepo(), prefs: {themeModeKey: start});
      await tapAndWait(t, find.bySemanticsLabel(RegExp('^Appearance')));
      await tapAndWait(t, find.text(label));

      expect(_appMode(t), mode);
      expect(
        containerOf(t).read(sharedPreferencesProvider).getString(themeModeKey),
        mode.name,
      );
      expect(find.byType(RadioListTile<ThemeMode>), findsNothing); // closed
      expect(find.bySemanticsLabel('Appearance, $label'), findsOneWidget);
    });
  }

  testWidgets('Dark gives the dark theme', (t) async {
    await pumpProfile(t, FakeProfileRepo(), prefs: {themeModeKey: 'dark'});
    expect(Theme.of(t.element(find.text('Log out'))).brightness, Brightness.dark);
  });

  test('a fresh container restores the stored mode', () async {
    for (final mode in ThemeMode.values) {
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await testPrefs({themeModeKey: mode.name}),
          ),
        ],
      );
      addTearDown(c.dispose);
      expect(c.read(themeModeProvider), mode);
    }
  });

  test('nothing or junk stored means system', () async {
    for (final stored in [<String, Object>{}, {themeModeKey: 'sepia'}]) {
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(await testPrefs(stored)),
        ],
      );
      addTearDown(c.dispose);
      expect(c.read(themeModeProvider), ThemeMode.system);
    }
  });
}
