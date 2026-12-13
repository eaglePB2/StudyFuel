import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_async_view.dart';
import 'package:studyfuel/features/browse/browse_back_button.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/checkout/checkout_body.dart';
import 'package:studyfuel/features/checkout/checkout_messages.dart';
import 'package:studyfuel/features/checkout/checkout_pay_bar.dart';
import 'package:studyfuel/features/checkout/providers/checkout_quote_notifier.dart';

/// Checkout: pickup details, invoice summary and the PayPal button. Quotes
/// the cart on open; pulling down quotes again.
class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartIsEmpty = ref.watch(cartProvider.select((c) => c.isEmpty));
    return Scaffold(
      appBar: AppBar(
        leading: const BrowseBackButton(),
        title: const Text('Checkout'),
      ),
      body: SafeArea(
        top: false,
        child: cartIsEmpty
            ? SfEmptyState(
                icon: Icons.shopping_cart_outlined,
                title: 'Your cart is empty',
                actionLabel: 'Browse menu',
                onAction: () => context.go(Routes.studentMenu),
              )
            : BrowseAsyncView<CheckoutView>(
                value: ref.watch(checkoutQuoteProvider),
                loading: const BrowseLoading(
                  label: 'Loading checkout',
                  child: _CheckoutSkeleton(),
                ),
                error: (e) {
                  final error = ApiException.of(e);
                  final editCart = CheckoutMessages.needsCartEdit(error);
                  return Semantics(
                    liveRegion: true,
                    container: true,
                    child: SfErrorState(
                      message: CheckoutMessages.messageFor(error),
                      retryLabel: editCart ? 'Back to cart' : 'Try again',
                      retryIcon: editCart
                          ? Icons.shopping_cart_outlined
                          : Icons.refresh,
                      onRetry: editCart
                          ? () => context.go(Routes.studentCart)
                          : () => ref
                                .read(checkoutQuoteProvider.notifier)
                                .refresh(),
                    ),
                  );
                },
                data: (view) => Column(
                  children: [
                    Expanded(child: CheckoutBody(view: view)),
                    CheckoutPayBar(quote: view.quote),
                  ],
                ),
              ),
      ),
    );
  }
}

class _CheckoutSkeleton extends StatelessWidget {
  const _CheckoutSkeleton();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
      child: const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(SfSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SfSkeleton.line(width: 140, height: 22),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.box(height: 56),
            SizedBox(height: SfSpacing.xl),
            SfSkeleton.line(width: 180, height: 22),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.box(height: 72),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.box(height: 72),
          ],
        ),
      ),
    ),
  );
}
