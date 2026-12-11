import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/browse/merchant_status.dart';

/// "Sold by" row on the food page: shop name and open/closed, tapping opens
/// the shop. One screen-reader node.
class FoodMerchantRow extends ConsumerWidget {
  const FoodMerchantRow({required this.merchant, super.key});

  final MerchantSummary merchant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final paused = isPausedNow(ref, merchant);
    final state = paused ? 'paused' : (merchant.isOpenNow ? 'open' : 'closed');
    return Semantics(
      container: true,
      button: true,
      label: '${merchant.name}, $state, view partner',
      onTap: () => context.push(Routes.merchantDetails(merchant.id)),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(SfSpacing.sm),
        onTap: () => context.push(Routes.merchantDetails(merchant.id)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SfSizes.minTouchTarget),
          child: Row(
            children: [
              Icon(
                Icons.storefront,
                size: SfSizes.iconMd,
                color: context.sf.textSecondary,
              ),
              const SizedBox(width: SfSpacing.sm),
              Expanded(
                child: Wrap(
                  spacing: SfSpacing.sm,
                  runSpacing: SfSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(merchant.name, style: text.titleMedium),
                    merchantStatusPill(context, merchant, paused: paused),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
