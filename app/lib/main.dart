import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';

// Temporary entry point; replaced by the app shell.
void main() {
  runApp(
    MaterialApp(
      title: 'Studyfuel',
      theme: SfTheme.light(),
      darkTheme: SfTheme.dark(),
      themeMode: ThemeMode.system,
      home: const Scaffold(body: Center(child: Text('Studyfuel'))),
    ),
  );
}
