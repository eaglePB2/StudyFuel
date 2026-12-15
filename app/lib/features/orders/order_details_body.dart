import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/order_refund.dart';
import 'package:studyfuel/features/orders/order_item_rating_line.dart';
import 'package:studyfuel/features/orders/order_pickup_panel.dart';
import 'package:studyfuel/features/orders/order_status_timeline.dart';
import 'package:studyfuel/features/orders/orders_format.dart';
import 'package:studyfuel/features/orders/orders_polling.dart';
import 'package:studyfuel/features/orders/providers/orders_providers.dart';

/// A loaded order. Polls every 15 s while the order is active, the page is
/// on top and the app is resumed.
class OrderDetailsBody extends ConsumerStatefulWidget {
  const OrderDetailsBody({required this.order, super.key});

  final Order order;

  @override
  ConsumerState<OrderDetailsBody> createState() => _OrderDetailsBodyState();
}

class _OrderDetailsBodyState extends ConsumerState<OrderDetailsBody> {
  late final PollingTimer _poll = PollingTimer(
    interval: orderDetailPollInterval,
    onTick: () =>
        ref.read(orderDetailProvider(widget.order.id).notifier).refresh(),
  );
  bool _visible = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    _syncPoll();
  }

  @override
  void didUpdateWidget(OrderDetailsBody old) {
    super.didUpdateWidget(old);
    _syncPoll();
  }

  // Stops by itself once the order is collected.
  void _syncPoll() => _poll.enabled = _visible && widget.order.isActive;

  @override
  void dispose() {
    _poll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final status = order.orderStatus!;
    final text = Theme.of(context).textTheme;
    final token = order.pickupToken;
    final ready = order.readyAt;
    final refund = order.refund;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.all(SfSpacing.lg),
          children: [
            if (ref.watch(orderStaleProvider(order.id))) ...[
              const SfInlineBanner(
                message: 'Could not refresh, retrying',
                variant: SfBannerVariant.info,
              ),
              const SizedBox(height: SfSpacing.md),
            ],
            Text(order.merchantName, style: text.titleLarge),
            const SizedBox(height: SfSpacing.xs),
            Wrap(
              spacing: SfSpacing.md,
              runSpacing: SfSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  label: 'Order ${spokenCode(order.code)}',
                  excludeSemantics: true,
                  child: Text(
                    '#${order.code}',
                    style: SfText.tabular(
                      text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                // Live region on the status text only: TalkBack announces a
                // change without re-reading the whole screen.
                Semantics(
                  liveRegion: true,
                  container: true,
                  label: 'Order status: ${status.label}',
                  excludeSemantics: true,
                  child: SfStatusBadge(status: status),
                ),
              ],
            ),
            if (status == OrderStatus.refunded) ...[
              const SizedBox(height: SfSpacing.lg),
              SfInlineBanner(
                message: _refundNotice(context, refund),
                variant: SfBannerVariant.info,
              ),
            ],
            if (ready != null &&
                order.isActive &&
                status != OrderStatus.ready) ...[
              const SizedBox(height: SfSpacing.sm),
              Text(
                order.pickupAt == null
                    ? 'Ready around ${clockLabel(context, ready)}'
                    : 'Pickup at ${slotTime(order.pickupAt!)}',
                style: SfText.tabular(text.titleMedium),
              ),
            ],
            if (status == OrderStatus.ready) ...[
              const SizedBox(height: SfSpacing.lg),
              SfInlineBanner(
                message: 'Ready! Show this code at ${order.merchantName}.',
                variant: SfBannerVariant.success,
              ),
            ],
            if (order.isActive && token != null) ...[
              const SizedBox(height: SfSpacing.xl),
              Center(
                child: OrderPickupPanel(
                  orderCode: order.code,
                  pickupToken: token,
                ),
              ),
            ],
            if (status != OrderStatus.refunded) ...[
              const SizedBox(height: SfSpacing.xl),
              const SfSectionHeader(title: 'Progress'),
              OrderStatusTimeline(status: status, times: order.statusTimes),
            ],
            const SizedBox(height: SfSpacing.xl),
            const SfSectionHeader(title: 'Items'),
            for (final item in order.items) _ItemRow(order: order, item: item),
            const Divider(),
            Row(
              children: [
                Expanded(child: Text('Total', style: text.titleMedium)),
                SfPrice(sen: order.totalSen),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _refundNotice(BuildContext context, OrderRefund? refund) {
  final at = refund?.at;
  final head = at == null ? 'Refunded' : 'Refunded on ${dateLabel(context, at)}';
  final reason = refund?.reason ?? '';
  return reason.isEmpty ? head : '$head: $reason';
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.order, required this.item});

  final Order order;
  final OrderItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = item.id;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SfSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item.quantity}× ${item.name}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              SfPrice(sen: item.lineTotalSen),
            ],
          ),
          if (order.canRate &&
              order.orderStatus != OrderStatus.refunded &&
              id != null) ...[
            const SizedBox(height: SfSpacing.xs),
            Text(
              'Rate this item',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: context.sf.textSecondary,
              ),
            ),
            OrderItemRatingLine(
              itemName: item.name,
              saved: item.rating,
              onSave: (stars, comment) => ref
                  .read(orderDetailProvider(order.id).notifier)
                  .rate(id, stars, comment: comment),
            ),
          ],
        ],
      ),
    );
  }
}
