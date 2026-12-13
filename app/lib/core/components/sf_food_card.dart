import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_chip.dart';
import 'package:studyfuel/core/components/sf_network_image.dart';
import 'package:studyfuel/core/components/sf_price.dart';
import 'package:studyfuel/core/components/sf_rating_badge.dart';
import 'package:studyfuel/core/components/sf_status_pill.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Food list item: image slot, name, merchant, optional rating and tag,
/// price, a "Sold out" label when not [available], and an optional
/// quick-add button ([onAdd]).
///
/// Without [onAdd] the card is ONE screen-reader node ("Nasi Lemak, RM 8.50,
/// Kopi Corner, rating 4.5 of 5, sold out"). With [onAdd] the add button must
/// stay a separate operable node, so the card keeps its normal semantics.
class SfFoodCard extends StatelessWidget {
  const SfFoodCard({
    required this.name,
    required this.priceSen,
    required this.merchantName,
    this.originalPriceSen,
    this.tag,
    this.imageUrl,
    this.imageProvider,
    this.available = true,
    this.ratingAverage,
    this.ratingCount,
    this.onTap,
    this.onAdd,
    super.key,
  }) : assert(
         (ratingAverage == null) == (ratingCount == null),
         'Give both ratingAverage and ratingCount, or neither',
       );

  final String name;
  final int priceSen;
  final int? originalPriceSen;
  final String merchantName;
  final String? tag;

  /// Photo; the placeholder shows when null, loading or broken.
  final String? imageUrl;

  /// Overrides [imageUrl] (Widgetbook, tests).
  final ImageProvider? imageProvider;

  /// False shows a "Sold out" label and a muted price.
  final bool available;

  /// Both null = no rating yet (nothing is shown).
  final double? ratingAverage;
  final int? ratingCount;
  final VoidCallback? onTap;

  /// Non-null shows a 48dp add button.
  final VoidCallback? onAdd;

  /// The merged screen-reader label.
  String get semanticLabel => [
    name,
    SfPrice.format(priceSen),
    merchantName,
    if (ratingAverage != null) SfRatingBadge.spoken(ratingAverage!),
    ?tag,
    if (!available) 'sold out',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(SfSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SfNetworkImage(
                url: imageUrl,
                provider: imageProvider,
                fallbackIcon: Icons.restaurant_menu,
              ),
              const SizedBox(width: SfSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      merchantName,
                      style: text.bodyMedium?.copyWith(
                        color: context.sf.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (ratingAverage != null) ...[
                      const SizedBox(height: SfSpacing.xs),
                      SfRatingBadge(
                        average: ratingAverage!,
                        count: ratingCount!,
                      ),
                    ],
                    if (tag != null) ...[
                      const SizedBox(height: SfSpacing.xs),
                      SfChip.plain(label: tag!),
                    ],
                    const SizedBox(height: SfSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: SfSpacing.sm,
                            runSpacing: SfSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SfPrice(
                                sen: priceSen,
                                originalSen: originalPriceSen,
                                style: available
                                    ? null
                                    : text.titleMedium?.copyWith(
                                        color: context.sf.textSecondary,
                                      ),
                              ),
                              if (!available) const SfStatusPill.soldOut(),
                            ],
                          ),
                        ),
                        if (onAdd != null)
                          IconButton.filled(
                            tooltip: 'Add $name to cart',
                            onPressed: onAdd,
                            icon: const Icon(Icons.add),
                            style: IconButton.styleFrom(
                              fixedSize: const Size.square(
                                SfSizes.minTouchTarget,
                              ),
                              minimumSize: const Size.square(
                                SfSizes.minTouchTarget,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (onAdd != null) return card;
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: card,
    );
  }
}
