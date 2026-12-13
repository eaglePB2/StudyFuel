import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/checkout/payment_failure_view.dart';
import 'package:studyfuel/features/checkout/payment_progress_view.dart';
import 'package:studyfuel/features/checkout/payment_success_view.dart';
import 'package:studyfuel/features/checkout/payment_web_view_page.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';

/// The payment route: renders whatever step the payment state machine is in,
/// and goes back to checkout when it returns to idle (or opens idle).
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  @override
  void initState() {
    super.initState();
    // Opened with no payment under way (restored or deep-linked): nothing to
    // show, so leave. Later returns to idle are handled by the listener.
    if (ref.read(paymentProvider) is PaymentIdle) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.checkout);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(paymentProvider, (previous, next) {
      // After a success the screen is left with "Back to menu" instead.
      if (next is PaymentIdle && previous is! PaymentSucceeded) {
        if (context.canPop()) context.pop();
      }
    });
    return switch (ref.watch(paymentProvider)) {
      PaymentAwaitingApproval(:final created) => PaymentWebViewPage(
        created: created,
      ),
      PaymentCreating(:final message) => PaymentProgressView(
        message: message ?? 'Starting payment…',
      ),
      PaymentCapturing() => const PaymentProgressView(
        message: 'Confirming payment…',
      ),
      PaymentCancelling() => const PaymentProgressView(
        message: 'Cancelling payment…',
      ),
      final PaymentFailed failed => PaymentFailureView(failed: failed),
      PaymentSucceeded(:final order) => PaymentSuccessView(order: order),
      PaymentIdle() => const Scaffold(),
    };
  }
}
