import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/sf_palette.dart';

import '../../support/brand_finders.dart';
import '../theme/contrast_test.dart' show contrast;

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

  final themes = {
    Brightness.light: SfTheme.light(),
    Brightness.dark: SfTheme.dark(),
  };

  for (final brand in SfBrand.values) {
    for (final variant in SfBrandLogoVariant.values) {
      for (final MapEntry(key: brightness, value: theme) in themes.entries) {
        final expected =
            'assets/brand/${brand.name}-${variant.fileSuffix}'
            '${brightness == Brightness.dark ? '-on-dark' : ''}.svg';
        testWidgets(
          '${brand.name} ${variant.name} ${brightness.name}: $expected',
          (t) async {
            await pump(
              t,
              SfBrandLogo(brand: brand, variant: variant, height: 40),
              theme: theme,
            );
            final svg = svgOf(t, brand);
            expect((svg.bytesLoader as SvgAssetLoader).assetName, expected);
            expect(svg.semanticsLabel, brand.label);
            expect(svg.height, 40);
            expect(
              (await rootBundle.load(expected)).lengthInBytes,
              greaterThan(0),
            );
            expect(t.takeException(), isNull);
          },
        );

        test('${brand.name} ${variant.name} ${brightness.name}: pure path', () {
          final logo = SfBrandLogo(brand: brand, variant: variant);
          expect(logo.assetFor(brightness), expected);
        });
      }

      testWidgets(
        '${brand.name} ${variant.name} on-dark: flat fills >= 3:1 on the dark surface',
        (t) async {
          final logo = SfBrandLogo(brand: brand, variant: variant);
          final svg = await rootBundle.loadString(
            logo.assetFor(Brightness.dark),
          );
          final fills = RegExp(r'fill="(#[0-9A-Fa-f]{6})"')
              .allMatches(svg)
              .map((m) => m.group(1)!)
              .toSet();
          expect(fills, isNotEmpty);
          for (final hex in fills) {
            final c = Color(
              0xFF000000 | int.parse(hex.substring(1), radix: 16),
            );
            expect(
              contrast(c, SfPalette.darkSurface),
              greaterThanOrEqualTo(3.0),
              reason: '$hex in ${brand.name} ${variant.name} on-dark',
            );
          }
        },
      );
    }
  }

  testWidgets('renders under the partner dark theme without error', (t) async {
    await pump(
      t,
      const SfBrandLogo(brand: SfBrand.partnerfuel),
      theme: SfTheme.partnerDark(),
    );
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(
      (svgOf(t, SfBrand.partnerfuel).bytesLoader as SvgAssetLoader).assetName,
      'assets/brand/partnerfuel-wordmark-line-on-dark.svg',
    );
    expect(t.takeException(), isNull);
  });
}
