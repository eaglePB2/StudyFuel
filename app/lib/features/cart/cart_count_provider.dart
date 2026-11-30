import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';

/// Total quantity in the cart, for the nav badge.
final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider.select((c) => c.totalQuantity)),
);
