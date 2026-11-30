import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/payment_web_view.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';

/// The PayPal page with its app bar. Closing it (button or system Back)
/// cancels the payment.
class PaymentWebViewPage extends ConsumerWidget {
  const PaymentWebViewPage({required this.created, super.key});

  final CreatedOrder created;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(paymentProvider.notifier);
    final build = ref.watch(paymentWebViewBuilderProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) notifier.cancel();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Cancel payment',
            icon: const Icon(Icons.close),
            onPressed: notifier.cancel,
          ),
          title: const Text('PayPal'),
        ),
        body: SafeArea(
          top: false,
          child: build(
            PaymentWebViewSpec(
              approveUrl: created.payment.approveUrl,
              allowNavigation: notifier.allowNavigation,
            ),
          ),
        ),
      ),
    );
  }
}
