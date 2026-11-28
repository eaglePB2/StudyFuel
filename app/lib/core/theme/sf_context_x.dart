import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';

/// Shortcut access to design tokens: `context.sf.ready.bg`.
extension SfContextX on BuildContext {
  SfColors get sf => Theme.of(this).extension<SfColors>()!;
}
