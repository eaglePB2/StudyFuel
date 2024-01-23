import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'dart:convert';

class PostOrderStatusApi {
  Future<http.Response> postData(String apiUrl, String data) async {
    try {
      String? uid = await getUserToken.getFirebaseToken();

      // Convert the body data to a JSON string
      String jsonData = jsonEncode({
        "firebase_token": uid,
        "random_code": data,
      });

      final response = await http.post(
        Uri.parse(url + apiUrl),
        body: jsonData, // Use the JSON-encoded string as the body
        headers: setHeaders(),
      );

      return response;
    } catch (e) {
      debugPrint(
          "[post_order_status.dart] | Primary URL got error, error code is: $e");
      rethrow;
    }
  }

  Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}
