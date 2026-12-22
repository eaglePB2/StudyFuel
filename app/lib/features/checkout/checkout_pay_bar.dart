import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/checkout_messages.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';
import 'package:studyfuel/features/checkout/providers/pickup_choice_notifier.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// "Pay" button under the checkout. Enabled only when the quote says the
/// order can go ahead; opens the payment page once the server made the order.
class CheckoutPayBar extends ConsumerWidget {
  const CheckoutPayBar({required this.quote, super.key});

  final Quote quote;

  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    final payment = ref.read(paymentProvider.notifier);
    await payment.start();
    if (!context.mounted) {
      // Backed out while the order was being made: nothing will open the
      // payment page, so release the order and the Pay button.
      await payment.cancel();
      return;
    }
    if (ref.read(paymentProvider) is PaymentAwaitingApproval) {
      await context.push(Routes.checkoutPay);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payment = ref.watch(paymentProvider);
    final idle = payment is PaymentIdle;
    final choice = ref.watch(pickupChoiceProvider);
    final slot = choice.pickupAt;
    final minimum = payment is PaymentIdle ? payment.notice?.minimumSen : null;
    final belowMinimum = minimum != null && quote.totalSen < minimum;
    return SfBottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            choice.needsSlot
                ? CheckoutMessages.chooseTime
                : slot == null
                ? 'ASAP'
                : 'Pickup at ${slotTime(slot)}',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.sf.textSecondary),
          ),
          const SizedBox(height: SfSpacing.sm),
          SfButton(
            label: 'Pay · ${SfPrice.format(quote.totalSen)}',
            fullWidth: true,
            isLoading: payment is PaymentCreating,
            onPressed:
                quote.canOrder &&
                    !choice.needsSlot &&
                    !belowMinimum &&
                    (idle || payment is PaymentCreating)
                ? () => _pay(context, ref)
                : null,
          ),
        ],
      ),
    );
  }
}
