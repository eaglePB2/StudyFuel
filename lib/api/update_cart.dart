import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';

class UpdateCartApi {
  static const int maxRetries = 5;

  Future<http.Response> postData(
      int productId, int quantity) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        http.Response result =
            await postDataWithRetries(productId, quantity);
        return result;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          debugPrint('[update_cart.dart] | Error after $maxRetries retries: $e');
          rethrow;
        } else {
          debugPrint('Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }

  Future<http.Response> postDataWithRetries(
      int productId, int quantity) async {
    try {
      String? uid = await getUserToken.getFirebaseToken();

      final response = await http.post(
        Uri.parse('${url}cart/$productId/update'),
        body: json.encode({
          'firebase_token': uid,
          'product_quantity': quantity,
        }),
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      debugPrint(
          "[update_cart.dart] | Primary URL got error, error code is: $e");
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
