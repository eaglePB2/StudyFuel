import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/features/browse/browse_section_error.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/orders/providers/orders_providers.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';
import 'package:studyfuel/features/orders/review_tile.dart';

/// "Reviews" on the food page: the first three, then "See all reviews". It
/// loads and fails on its own, so a failing call never blanks the food page.
class FoodReviewsSection extends ConsumerWidget {
  const FoodReviewsSection({required this.foodId, super.key});

  final int foodId;

  static const preview = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(foodReviewsProvider(foodId));
    final now = ref.watch(clockProvider)();
    final items = state.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SfSectionHeader(title: 'Reviews'),
        if (state.status == PagedStatus.loading)
          Semantics(
            container: true,
            label: 'Loading reviews',
            child: const SfSkeleton.line(height: 48),
          )
        else if (state.status == PagedStatus.error)
          BrowseSectionError(
            error: state.error!,
            onRetry: ref.read(foodReviewsProvider(foodId).notifier).retry,
          )
        else if (items.isEmpty)
          Text(
            'No reviews yet',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: context.sf.textSecondary,
            ),
          )
        else ...[
          for (final r in items.take(preview)) ReviewTile(review: r, now: now),
          if (items.length > preview || state.hasMore)
            SfButton(
              label: 'See all reviews',
              variant: SfButtonVariant.text,
              onPressed: () => context.push(Routes.foodReviews(foodId)),
            ),
        ],
      ],
    );
  }
}
