import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/api/get_usertoken.dart';

class UpdateRatingApi {
  Future<http.Response> postData(String apiUrl, int orderId, int productId, double data) async {
    int rate = data.toInt();
    try {
      final response = await http.post(
        Uri.parse(url + apiUrl),
        headers: setHeaders(),
        body: jsonEncode({
          "firebase_token": await getUserToken.getFirebaseToken(),
          "product_id": orderId,
          "order_item_id": productId,
          "comment": "No comment",
          "value": rate,
        }),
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
