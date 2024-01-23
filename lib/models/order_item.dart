class OrderItem {
  String productName;
  double productPrice;
  int productQuantity;
  int productStatus;

  OrderItem.fromJson(Map<String, dynamic> json)
      : productName = json['product_name'],
        productPrice = double.parse(json['product_price']),
        productQuantity = json['product_quantity'],
        productStatus = json['order_status_id'];

  Map<String, dynamic> toJson() {
    return {
      'product_name': productName,
      'product_price': productPrice,
      'product_quantity': productQuantity,
      'product_status' : productStatus,
    };
  }
}
