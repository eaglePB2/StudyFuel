import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';

class PostOrderStatusApi {

  Future<http.Response> postData(String apiUrl, String data) async {
    try {
      final response = await http.post(
        Uri.parse(url + apiUrl),
        body: {
          "firebase_token": await getUserToken.getFirebaseToken(),
          "random_code": data,
        },
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      debugPrint("[post_order_status.dart] | Primary URL got error, error code is: $e");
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
