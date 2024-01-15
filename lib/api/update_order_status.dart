import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:merchantfuel/Services/api_url.dart';
import 'package:merchantfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;

class UpdateOrderStatusApi {
  static Future<void> postData(String apiUrl, int id) async {
    String? uid = await getUserToken.getFirebaseToken();

    try {
      //debugPrint("URL: " '${url + apiUrl}/$id/show');

      final response = await http.post(
        Uri.parse('${url + apiUrl}/$id/update'),
        body: jsonEncode({
          "firebase_token": uid,
          "order_status_id": 4
          }),
        headers: setHeaders(),
      );

      if (response.statusCode == 200) {
        //Map<String, dynamic> jsonResponse = json.decode(response.body);
        debugPrint('Product status updated successfully: ${response.body}');

      } else {
        throw Exception(
          'Failed to load data. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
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
