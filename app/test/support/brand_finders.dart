import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/components/components.dart';

/// The [SfBrandLogo] of [brand] (any variant).
Finder brandLogo(SfBrand brand) => find.byWidgetPredicate(
  (w) => w is SfBrandLogo && w.brand == brand,
  description: '${brand.label} logo',
);

/// The rendered [SvgPicture] under the [brand] logo: lets a test check asset and label.
SvgPicture svgOf(WidgetTester t, SfBrand brand) => t.widget<SvgPicture>(
  find.descendant(of: brandLogo(brand), matching: find.byType(SvgPicture)),
);
