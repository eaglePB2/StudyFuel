import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_brand.dart';
import 'package:studyfuel/core/components/sf_brand_logo_variant.dart';

/// A brand logo from the bundled SVGs (`assets/brand/`, traced from `brand/source-png`). Every in-app logo goes
/// through this widget. Logos keep their own colours: never tint them. The Android launcher icon and native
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

  /// Asset path, e.g. `assets/brand/partnerfuel-wordmark-line.svg`.
  String get asset => 'assets/brand/${brand.name}-${variant.fileSuffix}.svg';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      height: height,
      semanticsLabel: brand.label,
      fit: BoxFit.contain,
    );
  }
}
