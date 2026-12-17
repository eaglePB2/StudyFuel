import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/merchant_orders/new_order_alert.dart';
import 'package:studyfuel/features/merchant_orders/new_order_banner.dart';
import 'package:studyfuel/features/merchant_orders/partner_orders_messages.dart';
import 'package:studyfuel/features/merchant_orders/providers/partner_orders_providers.dart';
import 'package:studyfuel/features/merchant_store/pause_chip.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart'
    show OrdersScope;
import 'package:studyfuel/features/orders/orders_format.dart';
import 'package:studyfuel/features/orders/orders_polling.dart';
import 'package:studyfuel/features/orders/paged_list_view.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

/// Poll rate of the active list (docs/api/partner-orders-v1.md).
const partnerOrdersPollInterval = orderDetailPollInterval;

/// Stall Orders tab: Active / History. The active list is polled while the
/// tab is on screen and the app is resumed, whichever segment is shown, so a
/// new paid order alerts even while the cook looks at History.
class MerchantOrdersScreen extends ConsumerStatefulWidget {
  const MerchantOrdersScreen({super.key});

  @override
  ConsumerState<MerchantOrdersScreen> createState() =>
      _MerchantOrdersScreenState();
}

class _MerchantOrdersScreenState extends ConsumerState<MerchantOrdersScreen> {
  OrdersScope _scope = OrdersScope.active;
  bool? _visible;

  late final PollingTimer _poll = PollingTimer(
    interval: partnerOrdersPollInterval,
    onTick: () =>
        ref.read(partnerOrdersProvider(OrdersScope.active).notifier).poll(),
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
        if (mounted) {
          ref.read(partnerOrdersProvider(OrdersScope.active).notifier).poll();
        }
      });
    }
    _visible = visible;
    _poll.enabled = visible;
  }

  @override
  void dispose() {
    _poll.dispose();
    super.dispose();
  }

  Future<void> _advance(PartnerOrder order) async {
    final message = await ref.read(advancingProvider.notifier).advance(order);
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(partnerOrdersProvider(OrdersScope.active));
    final provider = partnerOrdersProvider(_scope);
    final shown = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final fresh = ref.watch(newOrderAlertProvider);
    final muted = ref.watch(alertMutedProvider);
    final advancing = ref.watch(advancingProvider);
    return Scaffold(
      appBar: AppBar(
        // The partner header: the PartnerFuel wordmark. Screen readers still hear which screen this is.
        title: Semantics(
          header: true,
          label: 'PartnerFuel orders',
          excludeSemantics: true,
          child: const SfBrandLogo(brand: SfBrand.partnerfuel),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(SfSizes.minTouchTarget),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: SfSpacing.lg),
              child: PauseChip(),
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: muted ? 'Sound off' : 'Sound on',
            isSelected: muted,
            icon: const Icon(Icons.volume_up_outlined),
            selectedIcon: const Icon(Icons.volume_off_outlined),
            onPressed: ref.read(alertMutedProvider.notifier).toggle,
          ),
          Padding(
            padding: const EdgeInsets.only(right: SfSpacing.sm),
            child: SfButton(
              label: 'Scan',
              icon: Icons.qr_code_scanner,
              variant: SfButtonVariant.tonal,
              onPressed: () => context.push(Routes.merchantScan),
            ),
          ),
        ],
      ),
      // Stretch: every child gets the full width in every state. Without it
      // the column shrinks to its widest child, and the skeleton (no width of
      // its own) collapsed it to the pill's width: pill jumped left, body blank.
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fresh.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SfSpacing.lg,
                SfSpacing.sm,
                SfSpacing.lg,
                0,
              ),
              child: NewOrderBanner(
                orders: fresh,
                onDismiss: ref.read(newOrderAlertProvider.notifier).dismiss,
              ),
            ),
          if (shown.error != null && shown.status == PagedStatus.loaded)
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
                segments: [
                  ButtonSegment(
                    value: OrdersScope.active,
                    label: Badge(
                      isLabelVisible: active.items.isNotEmpty,
                      label: Text('${active.items.length}'),
                      offset: const Offset(SfSpacing.lg, -SfSpacing.sm),
                      child: const Text('Active'),
                    ),
                  ),
                  const ButtonSegment(
                    value: OrdersScope.history,
                    label: Text('History'),
                  ),
                ],
                selected: {_scope},
                onSelectionChanged: (s) => setState(() => _scope = s.first),
              ),
            ),
          ),
          Expanded(
            child: PagedListView<PartnerOrder>(
              state: shown,
              loadingLabel: 'Loading orders',
              messageFor: PartnerOrdersMessages.messageFor,
              onRefresh: notifier.refresh,
              onLoadMore: notifier.loadMore,
              onRetry: notifier.retry,
              empty: _scope == OrdersScope.active
                  ? const SfEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No orders waiting',
                      message: 'New paid orders appear here automatically.',
                    )
                  : const SfEmptyState(
                      icon: Icons.history,
                      title: 'No handed-over orders yet',
                      message: 'Orders you hand over show up here.',
                    ),
              itemBuilder: (context, o) => _scope == OrdersScope.active
                  ? _ActiveCard(
                      order: o,
                      isNew: fresh.any((f) => f.id == o.id),
                      isBusy: advancing.contains(o.id),
                      onAdvance: () => _advance(o),
                    )
                  : _historyCard(context, o),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(BuildContext context, PartnerOrder o) {
    final at = o.statusTimes.collected;
    final refunded = o.refundedAt;
    return SfOrderCard(
      orderCode: o.code,
      merchantName: o.customer,
      itemsSummary: o.itemsSummary,
      totalSen: o.totalSen,
      status: o.status,
      timeLabel: refunded != null
          ? 'Refunded ${clockLabel(context, refunded)}'
          : at == null
          ? ''
          : 'Handed over ${clockLabel(context, at)}',
    );
  }
}

class _ActiveCard extends ConsumerWidget {
  const _ActiveCard({
    required this.order,
    required this.isNew,
    required this.isBusy,
    required this.onAdvance,
  });

  final PartnerOrder order;
  final bool isNew;
  final bool isBusy;
  final VoidCallback onAdvance;

  static String _actionLabel(OrderStatus s) => switch (s) {
    OrderStatus.paid => 'Start preparing',
    OrderStatus.preparing => 'Mark ready',
    _ => 'Hand over',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paidAt = order.paidAt;
    final age = paidAt == null ? '' : relativeDate(paidAt, DateTime.now());
    final lines = [
      for (final i in order.items) (quantity: i.quantity, name: i.name),
    ];
    final pickup = order.pickupAt;
    final pickupLabel = pickup == null ? 'ASAP' : 'Pickup ${slotTime(pickup)}';
    final spoken = [
      'Order ${spokenCode(order.code)}',
      order.status.label.toLowerCase(),
      order.customer,
      for (final i in order.items) '${i.quantity} ${i.name}',
      pickupLabel,
      if (age.isNotEmpty) age,
    ].join(', ');
    return SfPartnerOrderCard(
      orderCode: order.code,
      customer: order.customer,
      items: lines,
      status: order.status,
      ageLabel: age,
      pickupLabel: pickupLabel,
      semanticLabel: spoken,
      highlight: isNew,
      actionLabel: _actionLabel(order.status),
      isActionLoading: isBusy,
      // "Hand over" opens the scanner: the QR proof is not bypassed.
      onAction: order.status == OrderStatus.ready
          ? () => context.push(Routes.merchantScan)
          : onAdvance,
    );
  }
}
