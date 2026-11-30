import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/data/food.dart';
import 'package:studyfuel/features/browse/food_merchant_row.dart';
import 'package:studyfuel/features/cart/add_to_cart_bar.dart';

/// The loaded food page: one scrolling column, so it works at 2.0x text and
/// in landscape.
class FoodDetailsBody extends StatelessWidget {
  const FoodDetailsBody({required this.food, super.key});

  final Food food;

  static const double _imageHeight = 180;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final f = food;
    final rating = f.rating;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SfSpacing.lg),
                children: [
                  _Hero(imageUrl: f.imageUrl),
                  const SizedBox(height: SfSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(f.name, style: text.headlineSmall),
                  ),
                  const SizedBox(height: SfSpacing.sm),
                  FoodMerchantRow(merchant: f.merchant),
                  const SizedBox(height: SfSpacing.md),
                  Wrap(
                    spacing: SfSpacing.md,
                    runSpacing: SfSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SfPrice(
                        sen: f.priceSen,
                        style: f.available
                            ? text.headlineSmall
                            : text.headlineSmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                      ),
                      if (!f.available) const SfStatusPill.soldOut(),
                    ],
                  ),
                  if (rating != null) ...[
                    const SizedBox(height: SfSpacing.sm),
                    SfRatingBadge(average: rating.average, count: rating.count),
                  ],
                  if (f.description != null) ...[
                    const SizedBox(height: SfSpacing.lg),
                    Text(f.description!, style: text.bodyLarge),
                  ],
                  if (f.tags.isNotEmpty) ...[
                    const SizedBox(height: SfSpacing.lg),
                    Wrap(
                      spacing: SfSpacing.sm,
                      runSpacing: SfSpacing.xs,
                      children: [
                        for (final t in f.tags) SfChip.plain(label: t),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            AddToCartBar(food: f),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.imageUrl});

  final String? imageUrl;

  static const _placeholder = SfImagePlaceholder(
    icon: Icons.restaurant_menu,
    size: FoodDetailsBody._imageHeight,
    width: double.infinity,
  );

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null) return _placeholder;
    return ClipRRect(
      borderRadius: SfRadius.mdAll,
      child: ExcludeSemantics(
        child: Image.network(
          url,
          height: FoodDetailsBody._imageHeight,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => _placeholder,
        ),
      ),
    );
  }
}
