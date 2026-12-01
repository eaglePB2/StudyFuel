import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';

/// A payment that did not complete: the reason, a retry when one makes
/// sense, and a way back to checkout.
class PaymentFailureView extends ConsumerWidget {
  const PaymentFailureView({required this.failed, super.key});

  final PaymentFailed failed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(paymentProvider.notifier);
    final canRetry = failed.retry != PaymentRetry.none;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) notifier.reset();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Payment'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  child: SfErrorState(
                    title: "Payment didn't finish",
                    message: failed.message,
                    onRetry: canRetry ? notifier.retry : null,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(SfSpacing.lg),
                child: SfButton(
                  label: 'Back to checkout',
                  variant: SfButtonVariant.outlined,
                  fullWidth: true,
                  onPressed: notifier.reset,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
