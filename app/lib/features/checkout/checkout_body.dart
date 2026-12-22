import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/checkout/checkout_line_tile.dart';
import 'package:studyfuel/features/checkout/checkout_messages.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';
import 'package:studyfuel/features/checkout/providers/checkout_quote_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';
import 'package:studyfuel/features/checkout/providers/pickup_choice_notifier.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// The scrolling part of checkout: notices, pickup and invoice summary.
class CheckoutBody extends ConsumerWidget {
  const CheckoutBody({required this.view, super.key});

  final CheckoutView view;

  Future<void> _fix(WidgetRef ref, void Function() change) {
    change();
    return ref.read(checkoutQuoteProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = view.quote;
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final text = Theme.of(context).textTheme;
    final payment = ref.watch(paymentProvider);
    final idleNotice = payment is PaymentIdle ? payment.notice : null;
    final shownNotice = idleNotice?.inPickup == true ? null : idleNotice;
    final minimum = shownNotice?.minimumSen;
    // The minimum warning goes away once the cart is big enough.
    final notice = minimum != null && quote.totalSen >= minimum
        ? null
        : shownNotice;
    final pickupNotice = idleNotice?.inPickup == true ? idleNotice : null;
    final blocking = quote.blocking;
    return RefreshIndicator(
      onRefresh: () => ref.read(checkoutQuoteProvider.notifier).refresh(),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(SfSpacing.lg),
            children: [
              if (notice != null) ...[
                SfInlineBanner(
                  message: notice.message,
                  variant: notice.variant,
                ),
                if (notice.minimumSen != null) ...[
                  const SizedBox(height: SfSpacing.sm),
                  SfButton(
                    label: 'Back to cart',
                    variant: SfButtonVariant.outlined,
                    fullWidth: true,
                    onPressed: () => context.go(Routes.studentCart),
                  ),
                ],
                const SizedBox(height: SfSpacing.lg),
              ],
              if (blocking != null) ...[
                SfInlineBanner(message: CheckoutMessages.blocking(blocking)),
                const SizedBox(height: SfSpacing.lg),
              ],
              const SfSectionHeader(title: 'Self-pickup'),
              _Pickup(quote: quote, notice: pickupNotice),
              const SizedBox(height: SfSpacing.xl),
              const SfSectionHeader(title: 'Invoice summary'),
              for (final line in quote.lines) ...[
                CheckoutLineTile(
                  key: ValueKey(line.foodId),
                  line: line,
                  name:
                      line.name ??
                      cart.lineFor(line.foodId)?.name ??
                      'Unavailable food',
                  unitPriceSen:
                      line.unitPriceSen ??
                      cart.lineFor(line.foodId)?.cachedPriceSen ??
                      0,
                  priceUpdated: view.priceUpdated.contains(line.foodId),
                  onRemove: () =>
                      _fix(ref, () => cartNotifier.remove(line.foodId)),
                  onSetToStock: () => _fix(
                    ref,
                    () => cartNotifier.setQty(line.foodId, line.stock),
                  ),
                ),
                const Divider(height: 1),
              ],
              const SizedBox(height: SfSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text('Total', style: text.titleLarge)),
                  SfPrice(sen: quote.totalSen, style: text.titleLarge),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pickup extends ConsumerWidget {
  const _Pickup({required this.quote, this.notice});

  final Quote quote;
  final PaymentNotice? notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final choice = ref.watch(pickupChoiceProvider);
    final choiceNotifier = ref.read(pickupChoiceProvider.notifier);
    final noSlots = quote.slots.isEmpty;
    final selected = quote.slots.indexWhere((s) => s.pickupAt == choice.slot);
    final secondary = text.bodyMedium?.copyWith(
      color: context.sf.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (notice != null) ...[
          SfInlineBanner(message: notice!.message, variant: notice!.variant),
          const SizedBox(height: SfSpacing.md),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.storefront,
              size: SfSizes.iconMd,
              color: context.sf.textSecondary,
            ),
            const SizedBox(width: SfSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(quote.merchant.name, style: text.titleMedium),
                  if (!choice.pickTime)
                    Text(
                      'Ready about ${quote.prepMinutes} min after payment',
                      style: secondary,
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: SfSpacing.md),
        SfRangeControl(
          labels: const ['ASAP', 'Pick a time'],
          semanticLabel: 'Pickup time',
          selected: choice.pickTime ? 1 : 0,
          disabled: noSlots ? const {1} : const {},
          onChanged: (i) => choiceNotifier.pickTime(i == 1),
        ),
        if (noSlots && quote.blocking == null) ...[
          const SizedBox(height: SfSpacing.sm),
          Text(CheckoutMessages.noSlots, style: secondary),
        ],
        if (choice.pickTime) ...[
          const SizedBox(height: SfSpacing.md),
          SfSlotWheel(
            options: [
              for (final s in quote.slots)
                SfSlotOption(
                  label: slotTime(s.pickupAt),
                  available: s.available,
                ),
            ],
            selected: selected < 0 ? null : selected,
            onSelected: (i) => choiceNotifier.select(quote.slots[i].pickupAt),
          ),
        ],
      ],
    );
  }
}
