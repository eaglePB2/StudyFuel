import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/cart/cart_line.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/cart/cart_stall_header.dart';
import 'package:studyfuel/features/cart/cart_state.dart';

/// Student Cart tab: the stall, one row per food, subtotal and Checkout.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    // The cart tab sits inside the shell's Scaffold, which would otherwise
    // show snackbars itself, over this bar. Its own messenger shows them
    // above the bar.
    return ScaffoldMessenger(
      child: Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: cart.isEmpty
            ? SfEmptyState(
                icon: Icons.shopping_cart_outlined,
                title: 'Your cart is empty',
                message: 'Pick something tasty from the menu.',
                actionLabel: 'Browse menu',
                onAction: () => context.go(Routes.studentMenu),
              )
            : _Lines(cart: cart),
        bottomNavigationBar: cart.isEmpty ? null : _CheckoutBar(cart: cart),
      ),
    );
  }
}

class _Lines extends ConsumerWidget {
  const _Lines({required this.cart});

  final CartState cart;

  void _remove(BuildContext context, WidgetRef ref, CartLine line) {
    final cart = ref.read(cartProvider);
    final notifier = ref.read(cartProvider.notifier);
    final index = cart.lines.indexOf(line);
    final (merchantId, merchantName) = (cart.merchantId!, cart.merchantName!);
    notifier.remove(line.foodId);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${line.name}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => notifier.restore(
              merchantId: merchantId,
              merchantName: merchantName,
              line: line,
              index: index,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider.notifier);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
          children: [
            CartStallHeader(
              merchantId: cart.merchantId!,
              name: cart.merchantName!,
            ),
            for (final line in cart.lines) ...[
              const Divider(height: 1),
              SfCartLine(
                key: ValueKey(line.foodId),
                name: line.name,
                unitPriceSen: line.cachedPriceSen,
                quantity: line.qty,
                onQuantityChanged: (q) => q == 0
                    ? _remove(context, ref, line)
                    : notifier.setQty(line.foodId, q),
                onRemove: () => _remove(context, ref, line),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart});

  final CartState cart;

  /// Below this window height (phone landscape) the subtotal moves into the
  /// button label, so the bar does not take most of the screen from the list.
  static const double _compactHeight = 480;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compact = MediaQuery.sizeOf(context).height < _compactHeight;
    return SfBottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!compact) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text('Subtotal', style: text.titleMedium)),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SfPrice(
                      sen: cart.subtotalSen,
                      style: text.titleLarge,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SfSpacing.md),
          ],
          Semantics(
            // The visible "Checkout · RM x" reads badly; say the subtotal.
            label: compact
                ? 'Checkout, subtotal ${SfPrice.format(cart.subtotalSen)}'
                : null,
            excludeSemantics: compact,
            button: compact,
            onTap: compact ? () => context.push(Routes.checkout) : null,
            child: SfButton(
              label: compact
                  ? 'Checkout · ${SfPrice.format(cart.subtotalSen)}'
                  : 'Checkout',
              fullWidth: true,
              onPressed: () => context.push(Routes.checkout),
            ),
          ),
        ],
      ),
    );
  }
}
