import 'dart:convert';
import 'package:http/http.dart' as http;

class PostPaymentApi {
  static String url = "http://studyfuel-laravel.test/api/studyfuel/";
  static String fallbackUrl = "http://192.168.1.68:802/api/studyfuel/";

  Future<http.Response> postData(Map<dynamic, dynamic> data, String apiUrl) async {
    try {
      final response = await http.post(
        Uri.parse('${fallbackUrl + apiUrl}/create'),
        body: jsonEncode(data),
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      print('Error during POST request: $e');
      return http.Response('Error during POST request', 500);
    }
  }

  Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}
