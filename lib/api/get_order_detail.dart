import 'dart:convert';
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/models/order_item.dart';

class CallOrderItemsApi {
  static const int maxRetries = 5;

  static Future<List<OrderItem>> postData(String apiUrl, int id) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        List<OrderItem> orderItemsList = await postDataWithRetries(apiUrl, id);
        return orderItemsList;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          print('Error after $maxRetries retries: $e');
          rethrow;
        } else {
          print('Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }



  static Future<List<OrderItem>> postDataWithRetries(String apiUrl, int id) async {
    String? uid = await getUserToken.getFirebaseToken();

    try {
      //debugPrint("URL: " '${url + apiUrl}/$id/show');

      final response = await http.post(
        Uri.parse('${url + apiUrl}/$id/show'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );
      if (response.statusCode == 200) {
        // Decode the response body
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        //print(jsonList);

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
              int productStatus = orderItem['order_status_id'];

              // Create an OrderItem object
              OrderItem orderItemObject = OrderItem.fromJson({
                'product_name': productName,
                'product_price': productPrice,
                'product_quantity': productQuantity,
                'order_status_id': productStatus
              });
 
              // Add the OrderItem object to the list
              orderItemsList.add(orderItemObject);

              // Use the extracted values as needed
              //debugPrint('Product Name: $productName, Product Price: $productPrice, Product Quantity: $productQuantity');
            }
          }
        }

        print(orderItemsList);

        return orderItemsList;
      } else {
        throw Exception(
            'Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      //debugPrint("[get_order.dart] | Primary URL got error, error code is: $e");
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
