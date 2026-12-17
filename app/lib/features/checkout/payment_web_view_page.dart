import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/payment_web_view.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';

/// The payment page with its app bar. System Back steps back inside it
/// first; on the first page, and on the close button, it asks before
/// cancelling the payment. A page that fails to load shows a retry.
class PaymentWebViewPage extends ConsumerStatefulWidget {
  const PaymentWebViewPage({required this.created, super.key});

  final CreatedOrder created;

  @override
  ConsumerState<PaymentWebViewPage> createState() => _PaymentWebViewPageState();
}

class _PaymentWebViewPageState extends ConsumerState<PaymentWebViewPage> {
  final _controls = PaymentWebViewControls();
  bool _loadFailed = false;
  // A new key rebuilds the web view, which loads the approve URL again.
  int _attempt = 0;
  // Back and the close button are ignored while the cancel dialog is up.
  bool _dialogOpen = false;

  Future<void> _back() async {
    if (!_loadFailed && await _controls.goBack()) return;
    if (mounted) await _confirmCancel();
  }

  Future<void> _confirmCancel() async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    // Read before the await: the page may be disposed by the time it returns.
    final notifier = ref.read(paymentProvider.notifier);
    final nav = Navigator.of(context, rootNavigator: true);
    // Approval, cancel_url or any other state change closes the dialog.
    final sub = ref.listenManual(paymentProvider, (_, state) {
      if (state is! PaymentAwaitingApproval) nav.pop(false);
    });
    final cancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel payment?'),
        content: const Text('Your cart stays as it is.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep paying'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel payment'),
          ),
        ],
      ),
    );
    sub.close();
    _dialogOpen = false;
    if (cancel ?? false) await notifier.cancel();
  }

  void _retry() => setState(() {
    _loadFailed = false;
    _attempt++;
  });

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(paymentProvider.notifier);
    final build = ref.watch(paymentWebViewBuilderProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Cancel payment',
            icon: const Icon(Icons.close),
            onPressed: _confirmCancel,
          ),
          title: const Text('Payment'),
        ),
        body: SafeArea(
          top: false,
          child: _loadFailed
              ? _LoadFailed(onRetry: _retry, onCancel: notifier.cancel)
              : KeyedSubtree(
                  key: ValueKey(_attempt),
                  child: build(
                    PaymentWebViewSpec(
                      approveUrl: widget.created.payment.approveUrl,
                      allowNavigation: notifier.allowNavigation,
                      controls: _controls,
                      onLoadError: () => setState(() => _loadFailed = true),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Shown instead of the web view when the payment page did not load. Cancel goes
/// straight to cancelling (no dialog): nothing was entered there yet.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry, required this.onCancel});

  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            container: true,
            child: SfErrorState(
              title: "Couldn't load the payment page",
              message: 'Check your connection and try again.',
              retryLabel: 'Retry',
              onRetry: onRetry,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(SfSpacing.lg),
          child: SfButton(
            label: 'Cancel',
            variant: SfButtonVariant.outlined,
            fullWidth: true,
            onPressed: onCancel,
          ),
        ),
      ],
    );
  }
}
