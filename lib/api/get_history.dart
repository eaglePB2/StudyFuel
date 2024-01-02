import 'dart:convert';
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/models/history.dart';

class CallHistoryApi {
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
        Map<String, dynamic> jsonResponse = json.decode(response.body);

        List<dynamic> jsonList = jsonResponse["data"];

        // print("list started!");
        // print(jsonList);
        // print("list completed!");

        // Convert the JSON list to a list of History objects
        List<History> histories = jsonList.map((json) => History.fromJson(json)).toList();
        List<History> filteredHistorys = histories.where((order) => order.shouldInclude()).toList();
        return filteredHistorys;
      } else { 
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Primary URL got error: ");
      print(e);
      return [];
    }
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}