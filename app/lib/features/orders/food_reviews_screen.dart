import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/browse_back_button.dart';
import 'package:studyfuel/features/browse/browse_not_found.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/orders/data/review.dart';
import 'package:studyfuel/features/orders/paged_list_view.dart';
import 'package:studyfuel/features/orders/providers/orders_providers.dart';
import 'package:studyfuel/features/orders/review_tile.dart';

/// All reviews of a food, paginated. [id] is null when the link's id is not a
/// number.
class FoodReviewsScreen extends ConsumerWidget {
  const FoodReviewsScreen({required this.id, super.key});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    return Scaffold(
      appBar: AppBar(
        leading: const BrowseBackButton(),
        title: const Text('Reviews'),
      ),
      body: SafeArea(
        top: false,
        child: id == null
            ? const BrowseNotFound.food()
            : _List(foodId: id),
      ),
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.foodId});

  final int foodId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = foodReviewsProvider(foodId);
    final notifier = ref.read(provider.notifier);
    final now = ref.watch(clockProvider)();
    return PagedListView<Review>(
      state: ref.watch(provider),
      loadingLabel: 'Loading reviews',
      onRefresh: notifier.refresh,
      onLoadMore: notifier.loadMore,
      onRetry: notifier.retry,
      empty: const SfEmptyState(
        icon: Icons.rate_review_outlined,
        title: 'No reviews yet',
      ),
      itemBuilder: (context, r) => ReviewTile(review: r, now: now),
    );
  }
}
