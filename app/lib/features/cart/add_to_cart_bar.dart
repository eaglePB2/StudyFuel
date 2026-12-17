import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/data/food.dart';
import 'package:studyfuel/features/browse/merchant_status.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';
import 'package:studyfuel/features/cart/cart_line.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/cart/cart_state.dart';
import 'package:studyfuel/features/cart/new_cart_dialog.dart';

/// Bottom bar of the food page: quantity stepper and "Add to cart" (or
/// "Update cart" when the food is already in the cart). Disabled with the
/// reason when the food is sold out or the stall is closed or paused.
class AddToCartBar extends ConsumerStatefulWidget {
  const AddToCartBar({required this.food, super.key});

  final Food food;

  @override
  ConsumerState<AddToCartBar> createState() => _AddToCartBarState();
}

class _AddToCartBarState extends ConsumerState<AddToCartBar> {
  late final int _max = math.max(
    1,
    math.min(widget.food.stock, CartLine.maxQty),
  );
  late int _qty = (ref.read(cartProvider).lineFor(widget.food.id)?.qty ?? 1)
      .clamp(1, _max);

  Food get _food => widget.food;

  /// Why the food cannot be ordered right now, or null.
  String? _blockedReason({required bool paused}) {
    if (!_food.available || _food.stock <= 0) return 'Sold out';
    // is_open_now already folds the pause in, so test the pause first.
    if (paused) return 'Stall paused';
    if (!_food.merchant.isOpenNow) return 'Stall closed';
    return null;
  }

  Future<void> _submit({required bool inCart}) async {
    final cart = ref.read(cartProvider);
    final notifier = ref.read(cartProvider.notifier);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final merchant = _food.merchant;
    final line = CartLine(
      foodId: _food.id,
      name: _food.name,
      cachedPriceSen: _food.priceSen,
      qty: _qty,
    );
    if (cart.isOtherStall(merchant.id)) {
      final ok = await confirmNewCart(context, oldStall: cart.merchantName!);
      if (!ok) return;
    }
    if (inCart) {
      notifier
        ..setQty(_food.id, _qty)
        ..updateCachedPrice(_food.id, _food.priceSen);
    }
    final added =
        inCart ||
        notifier.add(
          merchantId: merchant.id,
          merchantName: merchant.name,
          line: line,
        );
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          // An action makes a snackbar persistent by default; it must expire.
          persist: false,
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
          content: Text(
            !added
                ? 'Your cart is full (${CartState.maxLines} foods). '
                      'Remove one in your cart to add this.'
                : inCart
                ? 'Cart updated'
                : 'Added to cart',
          ),
          action: SnackBarAction(
            label: 'View cart',
            onPressed: () => router.go(Routes.studentCart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final inCart = cart.lineFor(_food.id) != null;
    final paused = isPausedNow(
      ref,
      _food.merchant,
      onEnded: () => ref.invalidate(foodDetailProvider(_food.id)),
    );
    final reason = _blockedReason(paused: paused);
    final String label;
    if (reason != null) {
      label = reason;
    } else if (inCart) {
      label = 'Update cart';
    } else {
      label = 'Add to cart · ${SfPrice.format(_food.priceSen * _qty)}';
    }
    final backAt = pausedBackAt(context, _food.merchant, paused: paused);
    return SfBottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (paused) ...[
            Text(
              backAt == null ? 'Paused for now' : 'Paused, back at $backAt',
              key: const Key('paused-helper'),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.sf.textSecondary),
            ),
            const SizedBox(height: SfSpacing.sm),
          ],
          Row(
            children: [
              SfQuantityStepper(
                value: _qty,
                min: 1,
                max: _max,
                itemLabel: _food.name,
                onChanged: reason == null
                    ? (q) => setState(() => _qty = q)
                    : null,
              ),
              const SizedBox(width: SfSpacing.lg),
              Expanded(
                child: SfButton(
                  label: label,
                  onPressed: reason == null
                      ? () => _submit(inCart: inCart)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
