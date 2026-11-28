import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

double _lin(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b);

/// WCAG 2.x contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// `7.12:1`, plus `AA` when at least 4.5.
String contrastLabel(Color fg, Color bg) {
  final r = contrastRatio(fg, bg);
  return '${r.toStringAsFixed(2)}:1 ${r >= 4.5 ? 'AA pass' : 'AA fail'}';
}
