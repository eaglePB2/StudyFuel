import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';

double _lin(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b);

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const min = 4.5;
  final themes = {
    'light': SfTheme.light(),
    'dark': SfTheme.dark(),
    'partner light': SfTheme.partnerLight(),
    'partner dark': SfTheme.partnerDark(),
  };

  for (final entry in themes.entries) {
    final name = entry.key;
    final s = entry.value.colorScheme;
    final sf = entry.value.extension<SfColors>()!;

    final pairs = <String, (Color, Color)>{
      'onPrimary/primary': (s.onPrimary, s.primary),
      'onSecondary/secondary': (s.onSecondary, s.secondary),
      'onTertiary/tertiary': (s.onTertiary, s.tertiary),
      'onError/error': (s.onError, s.error),
      'onSurface/surface': (s.onSurface, s.surface),
      'onSurfaceVariant/surface': (s.onSurfaceVariant, s.surface),
      'onPrimaryContainer/primaryContainer': (
        s.onPrimaryContainer,
        s.primaryContainer,
      ),
      'onSecondaryContainer/secondaryContainer': (
        s.onSecondaryContainer,
        s.secondaryContainer,
      ),
      'onTertiaryContainer/tertiaryContainer': (
        s.onTertiaryContainer,
        s.tertiaryContainer,
      ),
      'onErrorContainer/errorContainer': (s.onErrorContainer, s.errorContainer),
      'accent/surface': (sf.accent, s.surface),
      'textSecondary/surface': (sf.textSecondary, s.surface),
      'textSecondary/surfaceContainerLowest': (
        sf.textSecondary,
        s.surfaceContainerLowest,
      ),
      'textSecondary/surfaceContainerLow': (
        sf.textSecondary,
        s.surfaceContainerLow,
      ),
      'textSecondary/surfaceContainer': (sf.textSecondary, s.surfaceContainer),
      'textSecondary/surfaceContainerHigh': (
        sf.textSecondary,
        s.surfaceContainerHigh,
      ),
      'textSecondary/surfaceContainerHighest': (
        sf.textSecondary,
        s.surfaceContainerHighest,
      ),
      'onSurface/surfaceContainerLow': (s.onSurface, s.surfaceContainerLow),
      'onSurface/surfaceContainerHighest': (
        s.onSurface,
        s.surfaceContainerHighest,
      ),
      for (final st in OrderStatus.values)
        'status ${st.name} fg/bg': (st.colors(sf).fg, st.colors(sf).bg),
    };

    for (final p in pairs.entries) {
      test('$name ${p.key} >= $min:1', () {
        final ratio = contrast(p.value.$1, p.value.$2);
        // ignore: avoid_print
        print('CONTRAST $name ${p.key} = ${ratio.toStringAsFixed(2)}');
        expect(ratio, greaterThanOrEqualTo(min));
      });
    }
  }
}
