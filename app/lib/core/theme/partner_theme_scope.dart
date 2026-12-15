import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';

/// Gives [child] the PartnerFuel (violet) variant of the ambient theme when [partner] is true (the merchant role),
/// and leaves the theme alone otherwise. It always builds a [Theme], so toggling [partner] on sign-in or sign-out
/// keeps the navigator below it mounted. Light or dark follows the theme it replaces.
class PartnerThemeScope extends StatelessWidget {
  const PartnerThemeScope({
    required this.partner,
    required this.child,
    super.key,
  });

  final bool partner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ambient = Theme.of(context);
    final dark = ambient.brightness == Brightness.dark;
    return Theme(
      data: !partner
          ? ambient
          : (dark ? SfTheme.partnerDark() : SfTheme.partnerLight()),
      child: child,
    );
  }
}
