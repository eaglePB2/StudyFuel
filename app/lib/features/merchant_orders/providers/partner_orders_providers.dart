import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/partner_orders_messages.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart'
    show OrdersScope;
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

/// The stall's orders of one scope (active or history).
final partnerOrdersProvider = NotifierProvider.autoDispose
    .family<PartnerOrdersNotifier, PagedState<PartnerOrder>, OrdersScope>(
      PartnerOrdersNotifier.new,
    );

class PartnerOrdersNotifier extends PagedNotifier<PartnerOrder> {
  PartnerOrdersNotifier(this.scope);

  final OrdersScope scope;

  @override
  Future<PagedResult<PartnerOrder>> fetch(int page) async {
    final r = await ref
        .read(partnerOrdersRepositoryProvider)
        .listOrders(scope, page: page);
    if (scope != OrdersScope.active) return r;
    // The API never queues refunded orders; drop any that slip through.
    return PagedResult(
      items: r.items.where((o) => o.status != OrderStatus.refunded).toList(growable: false),
      currentPage: r.currentPage,
      lastPage: r.lastPage,
      perPage: r.perPage,
      total: r.total,
    );
  }
}

/// The status a card's button moves an order to; null when the order is not
/// advanced by the list (`ready` goes to the scanner, others are done).
OrderStatus? nextStatus(OrderStatus s) => switch (s) {
  OrderStatus.paid => OrderStatus.preparing,
  OrderStatus.preparing => OrderStatus.ready,
  _ => null,
};

/// Ids of orders with an advance request in flight (blocks double taps).
class AdvancingNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  /// Moves [order] one step, then reloads the active list. Returns a message
  /// to show, or null on success. An `invalid_transition` (someone else moved
  /// it) reloads and answers with the "moved on" copy.
  Future<String?> advance(PartnerOrder order) async {
    final to = nextStatus(order.status);
    if (to == null || state.contains(order.id)) return null;
    state = {...state, order.id};
    // Read before the await: the screen may go away mid-request.
    final repo = ref.read(partnerOrdersRepositoryProvider);
    final active = ref.read(partnerOrdersProvider(OrdersScope.active).notifier);
    try {
      await repo.advance(order.id, to);
      await active.refresh();
      return null;
    } on ApiException catch (e) {
      if (e.code == 'invalid_transition') await active.refresh();
      return PartnerOrdersMessages.messageFor(e);
    } finally {
      if (ref.mounted) state = {...state}..remove(order.id);
    }
  }
}

final advancingProvider =
    NotifierProvider.autoDispose<AdvancingNotifier, Set<int>>(
      AdvancingNotifier.new,
    );
