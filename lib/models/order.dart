import 'package:intl/intl.dart';

class Order {
  int id;
  String paymentCode;
  double singlePrice;
  double totalPrice;
  int totalQuantity;
  String date;
  int status;
  String productName;
  String capsuleImage;
  int partnerId;
  String memberName;
  String memberPhone;

  Order({
    required this.id,
    required this.paymentCode,
    required this.singlePrice,
    required this.totalPrice,
    required this.totalQuantity,
    required this.date,
    required this.status,
    required this.productName,
    required this.capsuleImage,
    required this.partnerId,
    required this.memberName,
    required this.memberPhone,
  });

  // Named constructor to create an Order object from a JSON map
  Order.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        paymentCode = json['order']['payment_id'],
        singlePrice = double.parse(json['products']['price'].toString()),
        totalPrice = double.parse(json['order']['total_price'].toString()),
        totalQuantity = json['products']['quantity'],
        date = _formatDate(json['order']['created_at']),
        status = json['order_status']['id'],
        productName = json['products']['name'],
        capsuleImage = json['products']['capsule_image'],
        partnerId = json['products']['partner_id'],
        memberName = json['order']['member']['username'],
        memberPhone = json['order']['member']['phone'];

  // Convert Order object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'paymentCode': paymentCode,
      'singlePrice': singlePrice,
      'totalPrice': totalPrice,
      'totalQuantity': totalQuantity,
      'date': date,
      'status': status,
      'productName': productName,
      'capsuleImage': capsuleImage,
      'partnerId': partnerId,
      'memberName' : memberName,
      'memberPhone' : memberPhone,
    };
  }

  static String _formatDate(String rawDate) {
    DateTime dateTime = DateTime.parse(rawDate);
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  bool shouldInclude() {
    return status == 1;
  }
}
