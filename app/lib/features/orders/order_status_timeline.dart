import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// Order received -> Preparing -> Ready -> Collected. A reached step has a
/// check icon and its time; an upcoming one an empty circle and "Not yet", so
/// state is never colour alone.
class OrderStatusTimeline extends StatelessWidget {
  const OrderStatusTimeline({
    required this.status,
    required this.times,
    super.key,
  });

  final OrderStatus status;
  final StatusTimes times;

  static const steps = [
    OrderStatus.paid,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.collected,
  ];

  DateTime? _timeOf(OrderStatus s) => switch (s) {
    OrderStatus.paid => times.paid,
    OrderStatus.preparing => times.preparing,
    OrderStatus.ready => times.ready,
    OrderStatus.collected => times.collected,
    OrderStatus.cancelled || OrderStatus.refunded => null,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = context.sf.textSecondary;
    return Column(
      children: [
        for (final s in steps)
          Builder(
            builder: (context) {
              // Fulfilment steps only: a non-step status (cancelled, refunded) reaches none.
              final reached = steps.indexOf(s) <= steps.indexOf(status);
              final time = _timeOf(s);
              final when = !reached
                  ? 'Not yet'
                  : (time == null ? 'Done' : clockLabel(context, time));
              return MergeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: SfSizes.minTouchTarget,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        reached
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: SfSizes.iconMd,
                        color: reached ? null : muted,
                      ),
                      const SizedBox(width: SfSpacing.md),
                      Expanded(
                        child: Text(
                          s.label,
                          style: text.titleMedium?.copyWith(
                            color: reached ? null : muted,
                            fontWeight: s == status ? FontWeight.w700 : null,
                          ),
                        ),
                      ),
                      Text(
                        when,
                        style: SfText.tabular(
                          text.bodyMedium?.copyWith(color: muted),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
