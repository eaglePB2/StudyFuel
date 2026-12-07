import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/merchant_sales/partner_sales_messages.dart';
import 'package:studyfuel/features/merchant_sales/providers/sales_providers.dart';
import 'package:studyfuel/features/orders/orders_format.dart';
import 'package:studyfuel/features/orders/paged_list_view.dart';

/// Every visible review of the stall's foods, newest first, loaded a page at
/// a time as the list scrolls.
class PartnerReviewsScreen extends ConsumerWidget {
  const PartnerReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(partnerReviewsProvider.notifier);
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: SafeArea(
        top: false,
        child: PagedListView<PartnerReview>(
          state: ref.watch(partnerReviewsProvider),
          loadingLabel: 'Loading reviews',
          messageFor: PartnerSalesMessages.messageFor,
          onRefresh: notifier.refresh,
          onLoadMore: notifier.loadMore,
          onRetry: notifier.retry,
          empty: const SfEmptyState(
            icon: Icons.rate_review_outlined,
            title: 'No reviews yet',
          ),
          itemBuilder: (context, r) => SfReviewTile(
            stars: r.stars,
            foodName: r.foodName,
            comment: r.comment,
            hiddenReason: r.hidden?.reason,
            byline: '${r.reviewer} · ${relativeDate(r.updatedAt, now)}',
          ),
        ),
      ),
    );
  }
}
