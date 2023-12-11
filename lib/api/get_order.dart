import 'dart:convert';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/models/order.dart';

class CallOrderApi {
  static String url = "http://studyfuel-laravel.test/api/studyfuel/";
  static String fallbackUrl = "http://192.168.1.68:802/api/studyfuel/";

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
      print("Primary URL got error: ");
      print(e);
      try {
        final response = await http.post(
        Uri.parse('${fallbackUrl + apiUrl}/index'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );
      if (response.statusCode == 200) {
        // Decode the response body
        Map<String, dynamic> jsonResponse = json.decode(response.body);

        List<dynamic> jsonList = jsonResponse["data"];

        print(jsonList);
        print("list completed!");

        // Convert the JSON list to a list of Order objects
        List<Order> orders = jsonList.map((json) => Order.fromJson(json)).toList();
        List<Order> filteredOrders = orders.where((order) => order.shouldInclude()).toList();
        return filteredOrders;
      } else { 
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
      } catch (e) {
        print("[get_order.dart] | Error code is: ");
        print(e);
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
