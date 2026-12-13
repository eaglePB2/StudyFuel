import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/merchant_status.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

/// Stall name with an open / closed / paused pill. If the stall cannot be loaded the
/// pill is left out; checkout still tells the truth.
class CartStallHeader extends ConsumerWidget {
  const CartStallHeader({
    required this.merchantId,
    required this.name,
    super.key,
  });

  final int merchantId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final merchant = ref
        .watch(merchantDetailProvider(merchantId))
        .asData
        ?.value
        .summary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SfSpacing.md),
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
                Text(name, style: Theme.of(context).textTheme.titleLarge),
                if (merchant != null)
                  merchantStatusPill(
                    context,
                    merchant,
                    paused: isPausedNow(
                      ref,
                      merchant,
                      onEnded: () =>
                          ref.invalidate(merchantDetailProvider(merchantId)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
