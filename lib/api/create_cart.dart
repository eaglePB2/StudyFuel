import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';

class CreateCartApi {
  static const int maxRetries = 5;

  Future<http.Response> postData(
      int productId, String productName, int productQuantity) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        http.Response result =
            await postDataWithRetries(productId, productName, productQuantity);
        return result;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          debugPrint('Error after $maxRetries retries: $e');
          rethrow;
        } else {
          debugPrint('[create_cart.dart] | Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }

  Future<http.Response> postDataWithRetries(
      int productId, String productName, int productQuantity) async {
    try {
      String? uid = await getUserToken.getFirebaseToken();

      final response = await http.post(
        Uri.parse('${url}cart/store'),
        body: json.encode({
          'firebase_token': uid,
          'product_id': productId,
          'product_name': productName,
          'product_quantity': productQuantity
        }),
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      debugPrint(
          "[create_cart.dart] | Primary URL got error, error code is: $e");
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
