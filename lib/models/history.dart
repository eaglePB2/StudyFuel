import 'package:intl/intl.dart';

class History {
  int id;
  String paymentCode;
  double totalPrice;
  int totalQuantity;
  String date;
  int status;

  History({
    required this.id,
    required this.paymentCode,
    required this.totalPrice,
    required this.totalQuantity,
    required this.date,
    required this.status,
  });

  // Named constructor to create an History object from a JSON map
  History.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        paymentCode = json['payment_id'],
        totalPrice = double.parse(json['total_price'].toString()),
        totalQuantity = json['quantity'],
        date = _formatDate(json['created_at']),
        status = json['status'] ?? 0;

  // Convert History object to JSON-serializable map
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

  bool shouldInclude() {
    return status == 2;
  }
}
