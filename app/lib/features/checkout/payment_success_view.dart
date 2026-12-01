import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';

/// "Payment successful" with the order code to read out at the stall. Back
/// only goes home: there is nothing to return to.
class PaymentSuccessView extends ConsumerWidget {
  const PaymentSuccessView({required this.order, super.key});

  final Order order;

  void _home(BuildContext context, WidgetRef ref) {
    context.go(Routes.studentMenu);
    ref.read(paymentProvider.notifier).reset();
  }

  /// Orders tab first, so Back from the order lands there.
  void _viewOrder(BuildContext context, WidgetRef ref) {
    context
      ..go(Routes.studentOrders)
      ..push(Routes.orderDetails(order.id));
    ref.read(paymentProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final ready = order.readyAt;
    final localizations = MaterialLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home(context, ref);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SfSizes.maxContentWidth,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SfSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      liveRegion: true,
                      container: true,
                      child: Column(
                        children: [
                          const _CheckBadge(),
                          const SizedBox(height: SfSpacing.xl),
                          Text(
                            'Payment successful',
                            style: text.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: SfSpacing.xl),
                          Text('Your order code', style: text.titleMedium),
                          const SizedBox(height: SfSpacing.xs),
                          SelectableText(
                            order.code,
                            style: SfText.tabular(
                              text.displaySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (ready != null) ...[
                            const SizedBox(height: SfSpacing.lg),
                            Text(
                              'Ready around ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(ready.toLocal()), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))} at ${order.merchantName}',
                              style: SfText.tabular(text.titleMedium),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: SfSpacing.xxl),
                    SfButton(
                      label: 'View order',
                      fullWidth: true,
                      onPressed: () => _viewOrder(context, ref),
                    ),
                    const SizedBox(height: SfSpacing.md),
                    SfButton(
                      label: 'Back to menu',
                      variant: SfButtonVariant.outlined,
                      fullWidth: true,
                      onPressed: () => _home(context, ref),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Brand green is a fill only, with a dark check on top.
class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    final ready = context.sf.ready;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(color: ready.bg, shape: BoxShape.circle),
        child: Padding(
          padding: const EdgeInsets.all(SfSpacing.lg),
          child: Icon(Icons.check, size: 48, color: ready.fg),
        ),
      ),
    );
  }
}
