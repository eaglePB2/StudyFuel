class Order {
  int id;
  // ignore: non_constant_identifier_names
  int order_id;
  List<OrderItem> orderItems;
  String name; // I'm assuming this is a property of OrderItem, not Order itself
  String imagePath;

  // Named constructor to create an Order object from a JSON map
  Order.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? 0,
        order_id = json['id'] ?? 0, // Use the order's ID here
        orderItems = List<OrderItem>.from((json['order_items'] as List<dynamic>)
            .map((orderItemJson) => OrderItem.fromJson(orderItemJson))),
        name = "", // You may want to set this based on order items
        imagePath = "assets/products/alpha.png";

  // Convert Order object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': order_id,
      'order_items': orderItems.map((orderItem) => orderItem.toJson()).toList(),
      'name': name,
      'imagePath': imagePath,
    };
  }
}

class OrderItem {
  int id;
  int orderId;
  String productName;
  double productPrice;
  int productQuantity;

  OrderItem.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? 0,
        orderId = json['order_id'] ?? 0,
        productName = json['product_name'] ?? "",
        productPrice = double.parse(json['product_price'] ?? "0.0"),
        productQuantity = json['product_quantity'] ?? 1;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_name': productName,
      'product_price': productPrice,
      'product_quantity': productQuantity,
    };
  }
}
