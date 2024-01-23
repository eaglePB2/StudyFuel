import 'dart:convert';
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/models/order_item.dart';

class CallOrderItemsApi {
  static const int maxRetries = 5;

  static Future<List<OrderItem>> postData(String apiUrl, int id) async {
    try {
      List<OrderItem> orderItemsList = await postDataWithRetries(apiUrl, id);
      return orderItemsList;
    } catch (e) {
      // Handle the error appropriately
      print('Error: $e');
      rethrow;
    }
  }

  static Future<List<OrderItem>> postDataWithRetries(String apiUrl, int id) async {
    try {
      String? uid = await getUserToken.getFirebaseToken();

      final response = await http.post(
        Uri.parse('${url + apiUrl}/$id/show'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );

      if (response.statusCode == 200) {
        return parseResponse(json.decode(response.body));
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
      rethrow;
    }
  }

  static List<OrderItem> parseResponse(Map<String, dynamic> jsonResponse) {
    List<OrderItem> orderItemsList = [];

    for (dynamic item in jsonResponse["data"]) {
      if (item.containsKey('order_items') && item['order_items'] is List) {
        List<dynamic> orderItems = item['order_items'];

        for (dynamic orderItem in orderItems) {
          orderItemsList.add(OrderItem.fromJson(orderItem));
        }
      }
    }

    return orderItemsList;
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}
