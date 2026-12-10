import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';

const themeModeKey = 'theme_mode';

/// System / Light / Dark, kept in shared_preferences and read synchronously.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(themeModeKey);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    try {
      await ref.read(sharedPreferencesProvider).setString(themeModeKey, mode.name);
    } on Object {
      // The choice still holds for this session; it just won't survive a restart.
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
