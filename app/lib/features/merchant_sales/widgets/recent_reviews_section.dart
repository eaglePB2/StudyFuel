import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// The newest reviews and a button to the full list. Nothing without reviews.
class RecentReviewsSection extends ConsumerWidget {
  const RecentReviewsSection({required this.reviews, super.key});

  final List<PartnerReview> reviews;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (reviews.isEmpty) return const SizedBox.shrink();
    final now = ref.watch(clockProvider)();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SfSectionHeader(title: 'Recent reviews'),
        for (final r in reviews) ...[
          SfReviewTile(
            stars: r.stars,
            foodName: r.foodName,
            comment: r.comment,
            byline: '${r.reviewer} · ${relativeDate(r.updatedAt, now)}',
          ),
          const SizedBox(height: SfSpacing.sm),
        ],
        SfButton(
          label: 'See all reviews',
          variant: SfButtonVariant.outlined,
          fullWidth: true,
          onPressed: () => context.push(Routes.merchantReviews),
        ),
      ],
    );
  }
}
