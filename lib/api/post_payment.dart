import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';

class PostPaymentApi {

  static const int maxRetries = 5;

  Future<http.Response> postData(Map<dynamic, dynamic> data, String apiUrl) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        http.Response result = await postDataWithRetries(data, apiUrl);
        return result;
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

  Future<http.Response> postDataWithRetries(Map<dynamic, dynamic> data, String apiUrl) async {
    try {
      final response = await http.post(
        Uri.parse('${url + apiUrl}/create'),
        body: jsonEncode(data),
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      debugPrint("[post_payment.dart] | Primary URL got error, error code is: $e");
      rethrow;
    }
  }

  Future<http.Response> postFailData(Map<dynamic, dynamic> data, String apiUrl) async {
    try {
      final response = await http.post(
        Uri.parse('${url + apiUrl}/update'),
        body: jsonEncode(data),
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      debugPrint("[post_payment.dart] | Primary URL got error, error code is: $e");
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
