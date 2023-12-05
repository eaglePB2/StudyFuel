class CartItem {
  final String name;
  final double price;
  int quantity;
  double ?totalPrice;

  CartItem({
    required this.name,
    required this.price,
    required this.quantity,
    this.totalPrice,
  });
}