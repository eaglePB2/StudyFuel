import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_brand.dart';
import 'package:studyfuel/core/components/sf_brand_logo_variant.dart';

/// A brand logo from the bundled SVGs (`assets/brand/`, traced from `brand/source-png`). Every in-app logo goes
/// through this widget. It picks the light or `-on-dark` file from the theme brightness (made by
/// `tools/brand_variants.py`). Logos keep their own colours: never tint them. The Android launcher icon and native
/// splash are the only PNG logos (Android draws them before Flutter starts).
class SfBrandLogo extends StatelessWidget {
  const SfBrandLogo({
    required this.brand,
    this.variant = SfBrandLogoVariant.wordmarkLine,
    this.height = 28,
    super.key,
  });

  final SfBrand brand;
  final SfBrandLogoVariant variant;
  final double height;

  /// Asset path for a surface: `assets/brand/partnerfuel-wordmark-line.svg` on light, the `-on-dark` copy on dark.
  String assetFor(Brightness brightness) {
    final onDark = brightness == Brightness.dark ? '-on-dark' : '';
    return 'assets/brand/${brand.name}-${variant.fileSuffix}$onDark.svg';
  }

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetFor(Theme.of(context).brightness),
      height: height,
      semanticsLabel: brand.label,
      fit: BoxFit.contain,
    );
  }
}
