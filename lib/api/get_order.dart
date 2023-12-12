import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/models/order.dart';

class CallOrderApi {
  static Future<List<dynamic>> postData(String apiUrl) async {
    String? uid = await getUserToken.getFirebaseToken();
    try {
      final response = await http.post(
        Uri.parse('${url + apiUrl}/index'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );

      if (response.statusCode == 200) {
        // Decode the response body
        List<dynamic> orders = json.decode(response.body);
        return orders;
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("[get_order.dart] | Primary URL got error, error code is: $e");
      try {
        final response = await http.post(
        Uri.parse('${fallbackUrl + apiUrl}/index'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );
      if (response.statusCode == 200) {
        // Decode the response body
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        debugPrint("Report:");
        print(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        // Convert the JSON list to a list of Order objects
        List<Order> orders = jsonList.map((json) => Order.fromJson(json)).toList();
        List<Order> filteredOrders = orders.where((order) => order.shouldInclude()).toList();
        return filteredOrders;
      } else { 
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
      } catch (e) {
        debugPrint("[get_order.dart] | Error code is: $e");
        rethrow;
      }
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
