import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/cart/cart_line.dart';

/// The cart: lines from ONE stall. Empty = no stall.
class CartState {
  const CartState({this.merchantId, this.merchantName, this.lines = const []});

  /// Null when the stored JSON is missing or corrupt.
  static CartState? tryParse(Object? json) {
    try {
      final m = asMap(json, 'cart');
      final lines = m.list('lines', CartLine.fromJson);
      if (lines.isEmpty) return null;
      return CartState(
        merchantId: m.req<int>('merchant_id'),
        merchantName: m.req<String>('merchant_name'),
        lines: lines,
      );
    } on FormatException {
      return null;
    }
  }

  /// Server limit on lines per order (docs/api/checkout-v1.md: 1-20 lines).
  static const maxLines = 20;

  final int? merchantId;
  final String? merchantName;
  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;

  int get totalQuantity => lines.fold(0, (sum, l) => sum + l.qty);

  /// A hint from cached prices; the quote is the truth.
  int get subtotalSen => lines.fold(0, (sum, l) => sum + l.lineTotalSen);

  CartLine? lineFor(int foodId) {
    for (final l in lines) {
      if (l.foodId == foodId) return l;
    }
    return null;
  }

  /// True when the cart holds food from another stall than [merchantId].
  bool isOtherStall(int merchantId) =>
      !isEmpty && this.merchantId != merchantId;

  Map<String, dynamic> toJson() => {
    'merchant_id': merchantId,
    'merchant_name': merchantName,
    'lines': [for (final l in lines) l.toJson()],
  };
}
