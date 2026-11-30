import 'package:studyfuel/features/browse/data/json_read.dart';

/// One food in the cart. [cachedPriceSen] is only a hint until checkout
/// quotes the real price.
class CartLine {
  const CartLine({
    required this.foodId,
    required this.name,
    required this.cachedPriceSen,
    required this.qty,
  });

  factory CartLine.fromJson(Object? json) {
    final m = asMap(json, 'cart line');
    return CartLine(
      foodId: m.req<int>('food_id'),
      name: m.req<String>('name'),
      cachedPriceSen: m.req<int>('price_sen'),
      qty: m.req<int>('qty').clamp(1, maxQty),
    );
  }

  /// Server limit per line (docs/api/checkout-v1.md).
  static const maxQty = 20;

  final int foodId;
  final String name;
  final int cachedPriceSen;
  final int qty;

  int get lineTotalSen => cachedPriceSen * qty;

  CartLine copyWith({int? cachedPriceSen, int? qty}) => CartLine(
    foodId: foodId,
    name: name,
    cachedPriceSen: cachedPriceSen ?? this.cachedPriceSen,
    qty: qty ?? this.qty,
  );

  Map<String, dynamic> toJson() => {
    'food_id': foodId,
    'name': name,
    'price_sen': cachedPriceSen,
    'qty': qty,
  };
}
