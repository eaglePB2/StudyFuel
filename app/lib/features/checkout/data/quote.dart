import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';

/// Why a quote line cannot be ordered (docs/api/checkout-v1.md).
enum LineProblem {
  unavailable,
  soldOut,
  insufficientStock;

  static LineProblem? parse(String? code) => switch (code) {
    null => null,
    'unavailable' => unavailable,
    'sold_out' => soldOut,
    'insufficient_stock' => insufficientStock,
    _ => throw FormatException('unknown line problem "$code"'),
  };
}

/// Why the whole stall cannot take the order.
enum QuoteBlocking {
  merchantUnavailable,
  merchantClosed,
  merchantPaused,
  closingSoon;

  static QuoteBlocking? parse(String? code) => switch (code) {
    null => null,
    'merchant_unavailable' => merchantUnavailable,
    'merchant_closed' => merchantClosed,
    'merchant_paused' => merchantPaused,
    'closing_soon' => closingSoon,
    _ => throw FormatException('unknown blocking reason "$code"'),
  };
}

class QuoteLine {
  const QuoteLine({
    required this.foodId,
    required this.name,
    required this.unitPriceSen,
    required this.quantity,
    required this.lineTotalSen,
    required this.stock,
    required this.problem,
  });

  factory QuoteLine.fromJson(Object? json) {
    final m = asMap(json, 'quote line');
    return QuoteLine(
      foodId: m.req<num>('food_id').toInt(),
      name: m.opt<String>('name'),
      unitPriceSen: m.opt<int>('unit_price_sen'),
      quantity: m.req<int>('quantity'),
      lineTotalSen: m.req<int>('line_total_sen'),
      stock: m.req<int>('stock'),
      problem: LineProblem.parse(m.opt<String>('problem')),
    );
  }

  final int foodId;

  /// Null for an `unavailable` food.
  final String? name;
  final int? unitPriceSen;
  final int quantity;
  final int lineTotalSen;
  final int stock;
  final LineProblem? problem;
}

/// One 15-minute pickup time of today; `available: false` means full.
class PickupSlot {
  const PickupSlot({required this.pickupAt, required this.available});

  factory PickupSlot.fromJson(Object? json) {
    final m = asMap(json, 'pickup slot');
    return PickupSlot(
      pickupAt: DateTime.parse(m.req<String>('pickup_at')),
      available: m.req<bool>('available'),
    );
  }

  final DateTime pickupAt;
  final bool available;
}

class Quote {
  const Quote({
    required this.merchant,
    required this.lines,
    required this.totalSen,
    required this.blocking,
    required this.canOrder,
    required this.prepMinutes,
    this.slots = const [],
  });

  factory Quote.fromJson(Object? json) {
    final m = asMap(json, 'quote');
    return Quote(
      merchant: MerchantSummary.fromJson(m['merchant']),
      lines: m.list('lines', QuoteLine.fromJson),
      totalSen: m.req<int>('total_sen'),
      blocking: QuoteBlocking.parse(m.opt<String>('blocking')),
      canOrder: m.req<bool>('can_order'),
      prepMinutes: m.req<int>('prep_minutes'),
      slots: m['slots'] == null
          ? const []
          : m.list('slots', PickupSlot.fromJson),
    );
  }

  final MerchantSummary merchant;
  final List<QuoteLine> lines;
  final int totalSen;
  final QuoteBlocking? blocking;
  final bool canOrder;
  final int prepMinutes;

  /// Today's pickup times, ascending; empty when the stall has none.
  final List<PickupSlot> slots;
}
