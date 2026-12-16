import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

/// Every brand x variant. The theme addon (Light / Dark / Partner Light / Partner Dark) shows them on each surface.
class _AllLogos extends StatelessWidget {
  const _AllLogos();

  @override
  Widget build(BuildContext context) {
    return Stage(
      scroll: true,
      center: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final brand in SfBrand.values) ...[
            StageLabel(brand.label),
            Wrap(
              spacing: SfSpacing.xl,
              runSpacing: SfSpacing.lg,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final variant in SfBrandLogoVariant.values)
                  SfBrandLogo(brand: brand, variant: variant, height: 56),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

WidgetbookComponent sfBrandLogoComponent() {
  return WidgetbookComponent(
    name: 'Sf Brand Logo',
    useCases: [
      WidgetbookUseCase(
        name: 'All Brands',
        builder: (context) => const _AllLogos(),
      ),
      WidgetbookUseCase(
        name: 'Header Size',
        builder: (context) => const Stage(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SfBrandLogo(brand: SfBrand.studyfuel),
              SizedBox(height: SfSpacing.lg),
              SfBrandLogo(brand: SfBrand.partnerfuel),
            ],
          ),
        ),
      ),
    ],
  );
}
