import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:merchantfuel/Services/api_url.dart';
import 'package:merchantfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:merchantfuel/models/order.dart';

class CallOrderApi {
  static const int maxRetries = 5;

  static Future<List<Order>> postDataWithRetries(String apiUrl) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        List<Order> orderItemsList = await postData(apiUrl);
        return orderItemsList;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          print('Error after $maxRetries retries: $e');
          rethrow;
        } else {
          await Future.delayed(const Duration(seconds: 2));
          print('Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }

  static Future<List<Order>> postData(String apiUrl) async {
    String? uid = await getUserToken.getFirebaseToken();

    try {
      //debugPrint("URL: " '${url + apiUrl}/$id/show');

      final response = await http.post(
        Uri.parse('${url + apiUrl}/index'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        debugPrint(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        List<Order> orderItemsList = [];

        for (dynamic item in jsonList) {
          // Create an Order object using the updated fromJson constructor
          Order orderObject = Order.fromJson(item);

          // Add the Order object to the list
          orderItemsList.add(orderObject);
        }

        return orderItemsList;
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
