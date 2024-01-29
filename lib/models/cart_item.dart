class CartItem {
  final int id;
  final String name;
  final double price;
  int quantity;
  double ?totalPrice;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.totalPrice,
  });


  CartItem.fromJson(Map<String, dynamic> json)
  : id = json['id'],
    name = json['products']['name'],
    price = double.parse(json['products']['price']),
    quantity = json['product_quantity'],
    totalPrice = (double.parse(json['products']['price']) * json['product_quantity']);

  Map<String, dynamic> toJson() {
    return{
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'total_price': totalPrice
    };
  }
}
