class OrderItem {
  int OrderID;
  int productID;
  String productName;
  double productPrice;
  int productQuantity;
  int productStatus;
  int ratingValue;
  String partnerName;
  String shopPhone;
  String shopAddress;

  OrderItem.fromJson(Map<String, dynamic> json)
      : OrderID = json['id'],
        productID = json['product_id'],
        productName = json['product_name'],
        productPrice = double.parse(json['product_price']),
        productQuantity = json['product_quantity'],
        productStatus = json['order_status_id'],
        ratingValue =
            json['rating']?.isNotEmpty == true ? json['rating'][0]['value'] : 0,
        partnerName = json['partner']?.isNotEmpty == true
            ? json['partner']['shop_name']
            : '',
        shopPhone = json['partner']?.isNotEmpty == true
            ? json['partner']['shop_phone']
            : '',
        shopAddress = json['partner']?.isNotEmpty == true
            ? json['partner']['address']
            : '';

  Map<String, dynamic> toJson() {
    return {
      'order_id': OrderID,
      'product_id': productID,
      'product_name': productName,
      'product_price': productPrice,
      'product_quantity': productQuantity,
      'product_status': productStatus,
      'rating_value': ratingValue,
      'partner_name': partnerName,
      'shop_phone': shopPhone,
      'address': shopAddress,
    };
  }
}
