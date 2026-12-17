import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';
import 'package:studyfuel/core/tokens/sf_elevation.dart';
import 'package:studyfuel/core/tokens/sf_palette.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// App theme. Dynamic Color is intentionally not used.
abstract final class SfTheme {
  static ThemeData light() => _build(
    ColorScheme.fromSeed(seedColor: SfPalette.brandBlue).copyWith(
      primary: SfPalette.brandBlue,
      onPrimary: SfPalette.white,
      primaryContainer: SfPalette.lightPrimaryContainer,
      onPrimaryContainer: SfPalette.lightOnPrimaryContainer,
      secondary: SfPalette.lightSecondary,
      onSecondary: SfPalette.white,
      secondaryContainer: SfPalette.lightSecondaryContainer,
      onSecondaryContainer: SfPalette.lightOnSecondaryContainer,
      tertiary: SfPalette.brandGreen,
      onTertiary: SfPalette.onGreen,
      tertiaryContainer: SfPalette.lightTertiaryContainer,
      onTertiaryContainer: SfPalette.lightOnTertiaryContainer,
      error: SfPalette.errorRed,
      onError: SfPalette.white,
      errorContainer: SfPalette.lightErrorContainer,
      onErrorContainer: SfPalette.lightOnErrorContainer,
      surface: SfPalette.lightSurface,
      onSurface: SfPalette.lightOnSurface,
      onSurfaceVariant: SfPalette.textSecondaryLight,
      outline: SfPalette.lightOutline,
      outlineVariant: SfPalette.lightOutlineVariant,
    ),
    SfColors.light,
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: SfPalette.brandBlue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: SfPalette.darkPrimary,
      onPrimary: SfPalette.darkOnPrimary,
      primaryContainer: SfPalette.darkPrimaryContainer,
      onPrimaryContainer: SfPalette.darkOnPrimaryContainer,
      secondary: SfPalette.darkSecondary,
      onSecondary: SfPalette.darkOnSecondary,
      secondaryContainer: SfPalette.darkSecondaryContainer,
      onSecondaryContainer: SfPalette.darkOnSecondaryContainer,
      tertiary: SfPalette.brandGreen,
      onTertiary: SfPalette.onGreen,
      tertiaryContainer: SfPalette.darkTertiaryContainer,
      onTertiaryContainer: SfPalette.darkOnTertiaryContainer,
      error: SfPalette.darkError,
      onError: SfPalette.darkOnError,
      errorContainer: SfPalette.darkErrorContainer,
      onErrorContainer: SfPalette.darkOnErrorContainer,
      surface: SfPalette.darkSurface,
      onSurface: SfPalette.darkOnSurface,
      onSurfaceVariant: SfPalette.textSecondaryDark,
      outline: SfPalette.darkOutline,
      outlineVariant: SfPalette.darkOutlineVariant,
    ),
    SfColors.dark,
  );

  /// PartnerFuel (merchant role): the student theme with the violet accent. Only the primary and secondary-container
  /// families and [SfColors.accent] change; order-status colours, error and everything else are shared.
  static ThemeData partnerLight() => _partnerLight;
  static ThemeData partnerDark() => _partnerDark;

  static final ThemeData _partnerLight = _build(
    light().colorScheme.copyWith(
      primary: SfPalette.partnerAccent,
      onPrimary: SfPalette.white,
      primaryContainer: SfPalette.partnerLightPrimaryContainer,
      onPrimaryContainer: SfPalette.partnerLightOnPrimaryContainer,
      secondaryContainer: SfPalette.partnerLightSecondaryContainer,
      onSecondaryContainer: SfPalette.partnerLightOnSecondaryContainer,
      surfaceTint: SfPalette.partnerAccent,
      inversePrimary: SfPalette.partnerDarkPrimary,
    ),
    SfColors.partnerLight,
  );

  static final ThemeData _partnerDark = _build(
    dark().colorScheme.copyWith(
      primary: SfPalette.partnerDarkPrimary,
      onPrimary: SfPalette.partnerDarkOnPrimary,
      primaryContainer: SfPalette.partnerDarkPrimaryContainer,
      onPrimaryContainer: SfPalette.partnerDarkOnPrimaryContainer,
      secondaryContainer: SfPalette.partnerDarkSecondaryContainer,
      onSecondaryContainer: SfPalette.partnerDarkOnSecondaryContainer,
      surfaceTint: SfPalette.partnerDarkPrimary,
      inversePrimary: SfPalette.partnerAccent,
    ),
    SfColors.partnerDark,
  );

  static ThemeData _build(ColorScheme scheme, SfColors sf) {
    const buttonMin = Size(SfSizes.minTouchTarget, SfSizes.minTouchTarget);
    const buttonShape = RoundedRectangleBorder(borderRadius: SfRadius.mdAll);
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: SfSpacing.xl,
      vertical: SfSpacing.md,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: SfText.fontFamily,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
    );
    // base.textTheme has no sizes until MaterialApp localizes it, so theme
    // styles captured here (app bar, nav labels) would render at the default
    // size. Merge in the M3 type scale explicitly.
    final text = Typography.englishLike2021.merge(base.textTheme);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      extensions: <ThemeExtension<dynamic>>[sf],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surfaceTint,
        elevation: SfElevation.level0,
        scrolledUnderElevation: SfElevation.level2,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        height: SfSizes.navBarHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: SfSizes.iconMd,
            color: s.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: text.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonMin,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SfSpacing.lg,
          vertical: SfSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: SfRadius.mdAll,
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SfRadius.mdAll,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SfRadius.mdAll,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SfRadius.mdAll,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: SfRadius.mdAll,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        padding: const EdgeInsets.symmetric(horizontal: SfSpacing.sm),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: SfRadius.smAll),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        elevation: SfElevation.level1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SfRadius.lg),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: scheme.surfaceTint,
        elevation: SfElevation.level0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: SfRadius.lgAll),
      ),
    );
  }
}
