import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';

class PostPaymentApi {

  Future<http.Response> postData(Map<dynamic, dynamic> data, String apiUrl) async {
    try {
      final response = await http.post(
        Uri.parse('${url + apiUrl}/create'),
        body: jsonEncode(data),
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      debugPrint("[post_payment.dart] | Primary URL got error, error code is: $e");
      try {
        final response = await http.post(
        Uri.parse('${fallbackUrl + apiUrl}/create'),
        body: jsonEncode(data),
        headers: setHeaders(),
      );
      //print(response.body);
      return response;
      } catch (e) {
        debugPrint("[post_payment.dart] | Fallback URL got error, error code is: $e");
        rethrow;
      }
    }
  }

  Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}
