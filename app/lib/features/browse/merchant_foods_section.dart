import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_async_view.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/browse/browse_section_error.dart';
import 'package:studyfuel/features/browse/data/food_summary.dart';
import 'package:studyfuel/features/browse/food_summary_card.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

/// A merchant's foods, by name. Fails and retries independently of the rest
/// of the merchant page.
class MerchantFoodsSection extends ConsumerWidget {
  const MerchantFoodsSection({required this.merchantId, super.key});

  final int merchantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrowseAsyncView<List<FoodSummary>>(
      value: ref.watch(merchantFoodsProvider(merchantId)),
      loading: const BrowseLoading(
        label: 'Loading food',
        child: Column(
          children: [
            SfSkeleton.box(height: 112),
            SizedBox(height: SfSpacing.sm),
            SfSkeleton.box(height: 112),
          ],
        ),
      ),
      error: (e) => BrowseSectionError(
        error: e,
        onRetry: () => ref.invalidate(merchantFoodsProvider(merchantId)),
      ),
      data: (foods) {
        if (foods.isEmpty) {
          return Text(
            'This shop has no food listed yet.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: context.sf.textSecondary),
          );
        }
        return Column(
          children: [for (final f in foods) FoodSummaryCard(food: f)],
        );
      },
    );
  }
}
