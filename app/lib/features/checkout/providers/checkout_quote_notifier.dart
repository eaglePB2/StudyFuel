import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/checkout/data/checkout_repository.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';

/// A quote plus the foods whose price changed since they went in the cart.
class CheckoutView {
  const CheckoutView(this.quote, this.priceUpdated);

  final Quote quote;

  /// Food ids flagged "Price updated". Kept for as long as the screen lives.
  final Set<int> priceUpdated;
}

Duration? _noRetry(int retryCount, Object error) => null;

/// The quote shown on the checkout screen. Lives only while that screen does.
final checkoutQuoteProvider =
    AsyncNotifierProvider.autoDispose<CheckoutQuoteNotifier, CheckoutView>(
      CheckoutQuoteNotifier.new,
      retry: _noRetry,
    );

class CheckoutQuoteNotifier extends AsyncNotifier<CheckoutView> {
  @override
  Future<CheckoutView> build() => _load(const {});

  /// Pull to refresh, retry, and after a fix action. A no-op on an empty
  /// cart (the screen shows its empty state instead).
  Future<void> refresh() async {
    if (ref.read(cartProvider).isEmpty) return;
    final seen = state.value?.priceUpdated ?? const <int>{};
    if (!state.hasValue) state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(seen));
  }

  /// Shows a quote the server returned with a `cart_invalid` error.
  void replace(Quote quote) {
    state = AsyncData(_view(quote, state.value?.priceUpdated ?? const {}));
  }

  Future<CheckoutView> _load(Set<int> seen) async {
    final quote = await ref
        .read(checkoutRepositoryProvider)
        .quote(ref.read(cartProvider));
    return _view(quote, seen);
  }

  /// Flags changed prices and refreshes the cached ones.
  CheckoutView _view(Quote quote, Set<int> seen) {
    final cart = ref.read(cartProvider);
    final changed = {...seen};
    for (final line in quote.lines) {
      final price = line.unitPriceSen;
      final cached = cart.lineFor(line.foodId)?.cachedPriceSen;
      if (price == null || cached == null || price == cached) continue;
      changed.add(line.foodId);
      ref.read(cartProvider.notifier).updateCachedPrice(line.foodId, price);
    }
    return CheckoutView(quote, changed);
  }
}
