import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/models/order_item.dart';

class CallOrderItemsApi {
  static Future<List<OrderItem>> postData(String apiUrl, int id) async {
    String? uid = await getUserToken.getFirebaseToken();

    try {
      debugPrint("URL: " '${fallbackUrl + apiUrl}/$id/show');

      final response = await http.post(
        Uri.parse('${fallbackUrl + apiUrl}/$id/show'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );
      if (response.statusCode == 200) {
        // Decode the response body
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        // Create a list to store OrderItem objects
        List<OrderItem> orderItemsList = [];

        // Loop through the list
        for (dynamic item in jsonList) {
          if (item.containsKey('order_items') && item['order_items'] is List) {
            List<dynamic> orderItems = item['order_items'];

            // Loop through order_items
            for (dynamic orderItem in orderItems) {
              // Extract product_name, product_price, and product_quantity
              String productName = orderItem['product_name'];
              String productPrice = orderItem['product_price'];
              int productQuantity = orderItem['product_quantity'];

              // Create an OrderItem object
              OrderItem orderItemObject = OrderItem.fromJson({
                'product_name': productName,
                'product_price': productPrice,
                'product_quantity': productQuantity,
              });
 
              // Add the OrderItem object to the list
              orderItemsList.add(orderItemObject);

              // Use the extracted values as needed
              debugPrint(
                  'Product Name: $productName, Product Price: $productPrice, Product Quantity: $productQuantity');
            }
          }
        }

        return orderItemsList;
      } else {
        throw Exception(
            'Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("[get_order.dart] | Primary URL got error, error code is: $e");
      rethrow;
    }
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}

// Execute Code:

/*
class AllOrderState extends State<AllOrder> {
  List<OrderItem> orderItems = [];

  @override
  void initState() {
    getOrders();
    super.initState();
  }

  getOrders() {
    CallOrderItemsApi.postData('products/view', 1).then((response) {
      setState(() {
        orderItems = response;
      });
    });
  }
}
*/

/// Class Format:
/*
class OrderItem {
  int id = 0;
  String title = "";
  double price = 0.0;

  OrderItem({required this.id, required this.title, required this.price});

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      title: json['title'],
      price: json['price'],
    );
  }
}
*/

/// View Mode:
/*
child: Column(
  children: orderItems.map((orderItem) {
    return GestureDetector(
      // Your GestureDetector code here
    );
  }).toList(),
),
*/
