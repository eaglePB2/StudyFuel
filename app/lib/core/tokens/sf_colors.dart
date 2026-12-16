import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_palette.dart';

/// Background / foreground ("on") pair for a status.
@immutable
class SfStatusColor {
  const SfStatusColor({required this.bg, required this.fg});

  final Color bg;
  final Color fg;

  static SfStatusColor lerp(SfStatusColor a, SfStatusColor b, double t) =>
      SfStatusColor(
        bg: Color.lerp(a.bg, b.bg, t)!,
        fg: Color.lerp(a.fg, b.fg, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is SfStatusColor && other.bg == bg && other.fg == fg;

  @override
  int get hashCode => Object.hash(bg, fg);
}

/// Brand and order-status colours. Statuses are identical for student and
/// merchant roles: [partnerLight] / [partnerDark] swap only [accent].
/// Always use [SfStatusColor.bg] as a fill with [SfStatusColor.fg] on top.
@immutable
class SfColors extends ThemeExtension<SfColors> {
  const SfColors({
    required this.accent,
    required this.brandGreen,
    required this.brandGrey,
    required this.textSecondary,
    required this.pending,
    required this.preparing,
    required this.ready,
    required this.collected,
    required this.cancelled,
  });

  /// Structure: selected nav, links, headers. Brand blue for students, violet for partners.
  final Color accent;

  /// Fill only (with dark text). Never text or icons on light surfaces.
  final Color brandGreen;

  /// Non-text / decorative only (3.95:1 on white).
  final Color brandGrey;

  /// Secondary TEXT colour; passes 4.5:1 on surface and card containers.
  final Color textSecondary;

  final SfStatusColor pending;
  final SfStatusColor preparing;
  final SfStatusColor ready;
  final SfStatusColor collected;
  final SfStatusColor cancelled;

  static const SfColors light = SfColors(
    accent: SfPalette.brandBlue,
    brandGreen: SfPalette.brandGreen,
    brandGrey: SfPalette.brandGrey,
    textSecondary: SfPalette.textSecondaryLight,
    pending: SfStatusColor(bg: SfPalette.amber, fg: SfPalette.onAmber),
    preparing: SfStatusColor(bg: SfPalette.brandBlue, fg: SfPalette.white),
    ready: SfStatusColor(bg: SfPalette.brandGreen, fg: SfPalette.onGreen),
    collected: SfStatusColor(bg: SfPalette.brandGrey, fg: SfPalette.onGrey),
    cancelled: SfStatusColor(bg: SfPalette.errorRed, fg: SfPalette.white),
  );

  static const SfColors dark = SfColors(
    accent: SfPalette.darkPrimary,
    brandGreen: SfPalette.brandGreen,
    brandGrey: SfPalette.brandGrey,
    textSecondary: SfPalette.textSecondaryDark,
    pending: SfStatusColor(bg: SfPalette.amber, fg: SfPalette.onAmber),
    preparing: SfStatusColor(
      bg: SfPalette.darkPrimary,
      fg: SfPalette.darkOnPrimary,
    ),
    ready: SfStatusColor(bg: SfPalette.brandGreen, fg: SfPalette.onGreen),
    collected: SfStatusColor(bg: SfPalette.brandGrey, fg: SfPalette.onGrey),
    cancelled: SfStatusColor(
      bg: SfPalette.darkError,
      fg: SfPalette.darkOnError,
    ),
  );

  /// Partner shell: the same tokens with the violet accent. Statuses are not touched.
  static final SfColors partnerLight = light.copyWith(
    accent: SfPalette.partnerAccent,
  );
  static final SfColors partnerDark = dark.copyWith(
    accent: SfPalette.partnerDarkPrimary,
  );

  @override
  SfColors copyWith({
    Color? accent,
    Color? brandGreen,
    Color? brandGrey,
    Color? textSecondary,
    SfStatusColor? pending,
    SfStatusColor? preparing,
    SfStatusColor? ready,
    SfStatusColor? collected,
    SfStatusColor? cancelled,
  }) => SfColors(
    accent: accent ?? this.accent,
    brandGreen: brandGreen ?? this.brandGreen,
    brandGrey: brandGrey ?? this.brandGrey,
    textSecondary: textSecondary ?? this.textSecondary,
    pending: pending ?? this.pending,
    preparing: preparing ?? this.preparing,
    ready: ready ?? this.ready,
    collected: collected ?? this.collected,
    cancelled: cancelled ?? this.cancelled,
  );

  @override
  SfColors lerp(ThemeExtension<SfColors>? other, double t) {
    if (other is! SfColors) return this;
    return SfColors(
      accent: Color.lerp(accent, other.accent, t)!,
      brandGreen: Color.lerp(brandGreen, other.brandGreen, t)!,
      brandGrey: Color.lerp(brandGrey, other.brandGrey, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      pending: SfStatusColor.lerp(pending, other.pending, t),
      preparing: SfStatusColor.lerp(preparing, other.preparing, t),
      ready: SfStatusColor.lerp(ready, other.ready, t),
      collected: SfStatusColor.lerp(collected, other.collected, t),
      cancelled: SfStatusColor.lerp(cancelled, other.cancelled, t),
    );
  }
}
