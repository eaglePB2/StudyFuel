class CartItem {
  final int id;
  final String name;
  final double price;
  final int product_id;
  int quantity;
  double ?totalPrice;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.product_id,
    required this.quantity,
    this.totalPrice,
  });


  CartItem.fromJson(Map<String, dynamic> json)
  : id = json['id'],
    name = json['products']['name'],
    price = double.parse(json['products']['price']),
    product_id = json['product_id'],
    quantity = json['product_quantity'],
    totalPrice = (double.parse(json['products']['price']) * json['product_quantity']);

  Map<String, dynamic> toJson() {
    return{
      'id': id,
      'name': name,
      'price': price,
      'product_id': product_id,
      'quantity': quantity,
      'total_price': totalPrice
    };
  }

   @override
  String toString() {
    return 'CartItem(id: $product_id, name: $name, quantity: $quantity, price: $price)';
  }
}
