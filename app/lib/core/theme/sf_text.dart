import 'package:material_ui/material_ui.dart';

/// Typography helpers.
abstract final class SfText {
  static const String fontFamily = 'Inter';

  /// Tabular figures for prices, times and order codes.
  static TextStyle tabular(TextStyle? base) => (base ?? const TextStyle())
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
