import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/orders_format.dart';
import 'package:studyfuel/features/orders/orders_polling.dart';
import 'package:studyfuel/features/orders/paged_list_view.dart';
import 'package:studyfuel/features/orders/providers/orders_providers.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

/// Student Orders tab: Active / History lists. The active list is polled
/// while the tab is on screen and the app is resumed.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  OrdersScope _scope = OrdersScope.active;
  bool? _visible;

  late final PollingTimer _poll = PollingTimer(
    interval: ordersListPollInterval,
    onTick: () =>
        ref.read(ordersListProvider(OrdersScope.active).notifier).poll(),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The shell keeps tabs alive but disables tickers on hidden ones, and a
    // page pushed over the shell does the same.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && _visible == false) {
      // Not during build: a provider may not change while the tree builds.
      Future<void>.microtask(() {
        if (mounted) ref.read(ordersListProvider(_scope).notifier).poll();
      });
    }
    _visible = visible;
    _syncPoll();
  }

  void _syncPoll() =>
      _poll.enabled = (_visible ?? true) && _scope == OrdersScope.active;

  @override
  void dispose() {
    _poll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = ordersListProvider(_scope);
    final notifier = ref.read(provider.notifier);
    final state = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      // Stretch: same fix as the partner screen; the skeleton has no width of
      // its own and used to shrink the column to the pill's width.
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SfSpacing.lg,
              SfSpacing.sm,
              SfSpacing.lg,
              0,
            ),
            child: Center(
              child: SegmentedButton<OrdersScope>(
                style: const ButtonStyle(
                  minimumSize: WidgetStatePropertyAll(
                    Size(0, SfSizes.minTouchTarget),
                  ),
                ),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: OrdersScope.active,
                    label: Text('Active'),
                  ),
                  ButtonSegment(
                    value: OrdersScope.history,
                    label: Text('History'),
                  ),
                ],
                selected: {_scope},
                onSelectionChanged: (s) => setState(() {
                  _scope = s.first;
                  _syncPoll();
                }),
              ),
            ),
          ),
          if (state.error != null && state.status == PagedStatus.loaded)
            const Padding(
              padding: EdgeInsets.fromLTRB(
                SfSpacing.lg,
                SfSpacing.sm,
                SfSpacing.lg,
                0,
              ),
              child: SfInlineBanner(
                message: 'Offline, retrying',
                variant: SfBannerVariant.info,
              ),
            ),
          Expanded(
            child: PagedListView<OrderSummary>(
              state: state,
              loadingLabel: 'Loading orders',
              onRefresh: notifier.refresh,
              onLoadMore: notifier.loadMore,
              onRetry: notifier.retry,
              empty: _scope == OrdersScope.active
                  ? SfEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No active orders',
                      message: 'Orders you have paid for show up here.',
                      actionLabel: 'Browse menu',
                      onAction: () => context.go(Routes.studentMenu),
                    )
                  : const SfEmptyState(
                      icon: Icons.history,
                      title: 'No past orders yet',
                      message: 'Collected orders show up here.',
                    ),
              itemBuilder: (context, o) => SfOrderCard(
                orderCode: o.code,
                merchantName: o.merchantName,
                itemsSummary: o.itemsSummary,
                totalSen: o.totalSen,
                status: o.status,
                timeLabel: _timeLabel(context, o),
                onTap: () => context.push(Routes.orderDetails(o.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _timeLabel(BuildContext context, OrderSummary o) {
    final refund = o.refund;
    if (refund != null) {
      final at = refund.at;
      return at == null ? 'Refunded' : 'Refunded ${dateLabel(context, at)}';
    }
    final collected = o.collectedAt;
    if (collected != null) {
      final date = dateLabel(context, collected);
      return 'Collected $date, ${clockLabel(context, collected)}';
    }
    final pickup = o.pickupAt;
    if (pickup != null) return 'Pickup at ${slotTime(pickup)}';
    final ready = o.readyAt;
    return ready == null ? '' : 'Ready around ${clockLabel(context, ready)}';
  }
}
