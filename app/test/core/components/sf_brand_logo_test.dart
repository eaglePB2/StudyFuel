import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';

import '../../support/brand_finders.dart';

void main() {
  Future<void> pump(WidgetTester t, Widget child, {ThemeData? theme}) async {
    await t.pumpWidget(
      MaterialApp(
        theme: theme ?? SfTheme.light(),
        home: Scaffold(body: child),
      ),
    );
    await t.pumpAndSettle();
  }

  for (final brand in SfBrand.values) {
    for (final variant in SfBrandLogoVariant.values) {
      testWidgets('${brand.name} ${variant.name}: SVG asset and label', (
        t,
      ) async {
        await pump(t, SfBrandLogo(brand: brand, variant: variant, height: 40));
        final svg = svgOf(t, brand);
        final loader = svg.bytesLoader as SvgAssetLoader;
        expect(
          loader.assetName,
          'assets/brand/${brand.name}-${variant.fileSuffix}.svg',
        );
        expect(svg.semanticsLabel, brand.label);
        expect(svg.height, 40);
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('renders under the partner dark theme without error', (t) async {
    await pump(
      t,
      const SfBrandLogo(brand: SfBrand.partnerfuel),
      theme: SfTheme.partnerDark(),
    );
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
