import 'package:material_ui/material_ui.dart';

/// Raw palette. Only the token files may contain hex values.
///
/// Brand seeds come from the Studyfuel logo. Green is a FILL with dark
/// on-colour text, never green text or icons on a light surface. Brand grey
/// `#808080` is only 3.95:1 on white, so it is used for non-text and
/// decorative elements and the "collected" fill. Secondary TEXT uses
/// [SfPalette.textSecondaryLight] / [SfPalette.textSecondaryDark].
abstract final class SfPalette {
  // Brand seeds.
  static const Color brandBlue = Color(0xFF004AAD);
  static const Color brandGreen = Color(0xFF7ED957);
  static const Color brandGrey = Color(0xFF808080);

  // Dark foregrounds used on green / amber / grey fills.
  static const Color onGreen = Color(0xFF0A2000);
  static const Color onAmber = Color(0xFF2B1E00);
  static const Color onGrey = Color(0xFF0A0A0A);
  static const Color white = Color(0xFFFFFFFF);

  /// The pickup QR is always black-on-white regardless of theme (scanners
  /// need the contrast), so these two do not vary with light/dark.
  static const Color qrBackground = Color(0xFFFFFFFF);
  static const Color qrModule = Color(0xFF000000);

  /// Fully transparent (system bars).
  static const Color transparent = Color(0x00000000);

  // Status fills.
  static const Color amber = Color(0xFFFFC107);
  static const Color errorRed = Color(0xFFBA1A1A);

  // Secondary text (derived neutrals that pass 4.5:1).
  static const Color textSecondaryLight = Color(0xFF595959);
  static const Color textSecondaryDark = Color(0xFFC4C6D0);

  // PartnerFuel sub-brand. The logo violet is #8C52FF (white text on it: 4.41:1, fails AA). The UI accent is darkened
  // until white text passes AA on the light surface too; coral (#FF5757) is a logo colour only, never a UI colour.
  static const Color partnerAccent = Color(0xFF8242FF);
  static const Color partnerLightPrimaryContainer = Color(0xFFEDE4FF);
  static const Color partnerLightOnPrimaryContainer = Color(0xFF1E0052);
  static const Color partnerDarkPrimary = Color(0xFFB592FF);
  static const Color partnerDarkOnPrimary = Color(0xFF2A0A66);
  static const Color partnerDarkPrimaryContainer = Color(0xFF4A25A8);
  static const Color partnerDarkOnPrimaryContainer = Color(0xFFEDE4FF);
  // Tonal buttons, selected segments, selected filter chips and banners read secondaryContainer.
  static const Color partnerLightSecondaryContainer = Color(0xFFE4DAF9);
  static const Color partnerLightOnSecondaryContainer = Color(0xFF1B1030);
  static const Color partnerDarkSecondaryContainer = Color(0xFF3F3558);
  static const Color partnerDarkOnSecondaryContainer = Color(0xFFE9DEFF);

  // Light scheme.
  static const Color lightPrimaryContainer = Color(0xFFD9E2FF);
  static const Color lightOnPrimaryContainer = Color(0xFF001945);
  static const Color lightSecondary = Color(0xFF455066);
  static const Color lightSecondaryContainer = Color(0xFFDDE3F5);
  static const Color lightOnSecondaryContainer = Color(0xFF101B2E);
  static const Color lightTertiaryContainer = Color(0xFFC8F5B0);
  static const Color lightOnTertiaryContainer = Color(0xFF0A2000);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF410002);
  static const Color lightSurface = Color(0xFFFAFAFC);
  static const Color lightOnSurface = Color(0xFF1A1B1F);
  static const Color lightOutline = Color(0xFF6F7280);
  static const Color lightOutlineVariant = Color(0xFFC4C6D0);

  // Dark scheme.
  static const Color darkPrimary = Color(0xFF9DB8FF);
  static const Color darkOnPrimary = Color(0xFF00205B);
  static const Color darkPrimaryContainer = Color(0xFF003A8A);
  static const Color darkOnPrimaryContainer = Color(0xFFD9E2FF);
  static const Color darkSecondary = Color(0xFFBDC7DC);
  static const Color darkOnSecondary = Color(0xFF283041);
  static const Color darkSecondaryContainer = Color(0xFF3E4759);
  static const Color darkOnSecondaryContainer = Color(0xFFDDE3F5);
  static const Color darkTertiaryContainer = Color(0xFF1F5000);
  static const Color darkOnTertiaryContainer = Color(0xFFC8F5B0);
  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);
  static const Color darkSurface = Color(0xFF121316);
  static const Color darkOnSurface = Color(0xFFE3E2E6);
  static const Color darkOutline = Color(0xFF8E909A);
  static const Color darkOutlineVariant = Color(0xFF44474F);
}
