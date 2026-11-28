import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_chip.dart';
import 'package:studyfuel/core/components/sf_image_placeholder.dart';
import 'package:studyfuel/core/components/sf_price.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Food list item: image slot, name, merchant, optional tag, price, and an
/// optional quick-add button ([onAdd]).
class SfFoodCard extends StatelessWidget {
  const SfFoodCard({
    required this.name,
    required this.priceSen,
    required this.merchantName,
    this.originalPriceSen,
    this.tag,
    this.onTap,
    this.onAdd,
    super.key,
  });

  final String name;
  final int priceSen;
  final int? originalPriceSen;
  final String merchantName;
  final String? tag;
  final VoidCallback? onTap;

  /// Non-null shows a 48dp add button.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(SfSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SfImagePlaceholder(icon: Icons.restaurant_menu),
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
                    if (tag != null) ...[
                      const SizedBox(height: SfSpacing.xs),
                      SfChip.plain(label: tag!),
                    ],
                    const SizedBox(height: SfSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: SfPrice(
                            sen: priceSen,
                            originalSen: originalPriceSen,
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
  }
}
