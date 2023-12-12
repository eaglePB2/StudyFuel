class OrderItem {
  String productName;
  double productPrice;
  int productQuantity;

  OrderItem.fromJson(Map<String, dynamic> json)
      : productName = json['product_name'] ?? "",
        productPrice = double.parse(json['product_price'] ?? "0.0"),
        productQuantity = json['product_quantity'] ?? 1;

  Map<String, dynamic> toJson() {
    return {
      'product_name': productName,
      'product_price': productPrice,
      'product_quantity': productQuantity,
    };
  }
}
