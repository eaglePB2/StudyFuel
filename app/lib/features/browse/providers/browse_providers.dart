import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/features/browse/data/browse_repository.dart';
import 'package:studyfuel/features/browse/data/food.dart';
import 'package:studyfuel/features/browse/data/food_summary.dart';
import 'package:studyfuel/features/browse/data/merchant.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/browse/data/tag.dart';

/// Riverpod 3 retries a failed provider up to 10 times by default, which
/// would keep a skeleton on screen for a minute before any error shows. Browse
/// shows the error at once and lets the user retry.
Duration? _noRetry(int retryCount, Object error) => null;

final merchantsProvider = FutureProvider.autoDispose<List<MerchantSummary>>(
  (ref) => ref.watch(browseRepositoryProvider).merchants(),
  retry: _noRetry,
);

final merchantDetailProvider = FutureProvider.autoDispose.family<Merchant, int>(
  (ref, id) => ref.watch(browseRepositoryProvider).merchant(id),
  retry: _noRetry,
);

final foodDetailProvider = FutureProvider.autoDispose.family<Food, int>(
  (ref, id) => ref.watch(browseRepositoryProvider).food(id),
  retry: _noRetry,
);

/// Home "Popular foods": top 5 by rating.
final popularFoodsProvider = FutureProvider.autoDispose<List<FoodSummary>>((
  ref,
) async {
  final page = await ref
      .watch(browseRepositoryProvider)
      .foods(sort: FoodSort.popular, perPage: 5);
  return page.items;
}, retry: _noRetry);

/// A merchant page's food list: all of its foods by name.
final merchantFoodsProvider = FutureProvider.autoDispose
    .family<List<FoodSummary>, int>((ref, merchantId) async {
      final page = await ref
          .watch(browseRepositoryProvider)
          .foods(merchantId: merchantId, sort: FoodSort.name, perPage: 50);
      return page.items;
    }, retry: _noRetry);

final popularTagsProvider = FutureProvider.autoDispose<List<Tag>>(
  (ref) => ref.watch(browseRepositoryProvider).popularTags(),
  retry: _noRetry,
);
