import 'package:intl/intl.dart';

class Order {
  int id;
  String paymentCode;
  double totalPrice;
  int totalQuantity;
  String date;
  int status;

  Order({
    required this.id,
    required this.paymentCode,
    required this.totalPrice,
    required this.totalQuantity,
    required this.date,
    required this.status,
  });
 
  // Named constructor to create an Order object from a JSON map
  Order.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        paymentCode = json['payment_id'],
        totalPrice = double.parse(json['total_price'].toString()),
        totalQuantity = json['quantity'],
        date = _formatDate(json['created_at']),
        status = json['order_status_id'];

  // Convert Order object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'paymentCode': paymentCode,
      'totalPrice': totalPrice,
      'totalQuantity': totalQuantity,
      'date': date,
      'status': status
    };
  }

  static String _formatDate(String rawDate) {
    DateTime dateTime = DateTime.parse(rawDate);
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  bool shouldInclude(int code) {
    return status == code;
  }
}

class OrderStatus {
  final int id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderStatus({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderStatus.fromJson(Map<String, dynamic> json) {
    return OrderStatus(
      id: json['id'],
      name: json['name'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}