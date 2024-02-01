import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/models/cart_item.dart';

class GetCartApi {
  static const int maxRetries = 5;

  static Future<List<CartItem>> postData() async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        List<CartItem> orderItemsList = await postDataWithRetries();
        return orderItemsList;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          debugPrint('Error after $maxRetries retries: $e');
          rethrow;
        } else {
          debugPrint('Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }



  static Future<List<CartItem>> postDataWithRetries() async {
    String? uid = await getUserToken.getFirebaseToken();
    try {
      final response = await http.post(
        Uri.parse('${url}cart/index'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );

      if (response.statusCode == 200) {
        // Decode the response body
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        // debugPrint("Report:");
        // print(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        print(jsonList);

        // Convert the JSON list to a list of Order objects
        List<CartItem> orders = jsonList.map((json) => CartItem.fromJson(json)).toList();
        return orders;
      } else { 
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("[get_cart.dart] | Primary URL got error, error code is: $e");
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

//Execute Code:

/*
class AllOrderState extends State<AllOrder> {
  var orders = <OrderInfo>[];

  @override
  void initState() {
    getOrders();
    super.initState();
  }

  getOrders(){
    GetApi().getPublicData('products/view').then((response){
      Iterable list = json.decode(response.body);
      orders = list.map((model)=>OrderInfo.fromJson(model)).toList();
    });
  }
}
*/

/// Class Format:
/*
class Order{
  int id=0;
  String title=""
  double price=""
  Order(int id, String title...){
    this.id=id;
    this.title=title;
    ...
  }

  OrderInfo.fromJson(Map json):
    id = json['id'],
    title=json['title],
    ...
    ...;
  };
*/

/// View Mode:
/*
child: Column(
  children: orders.map((food){
    return GestureDetector( //Optional?

    );
  }).toList();
),
 */
