import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:studyfuel/Services/api_url.dart';
import 'package:http/http.dart' as http;

class GetStatusApi {
  static const int maxRetries = 5;

  static Future<Map<int, String>> getData() async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        Map<int, String> orderItemsList = await getDataWithRetries();
        return orderItemsList;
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

  static Future<Map<int, String>> getDataWithRetries() async {
    try {
      http.Response response = await http.get(Uri.parse("${url2}orderstatus/list"));

      if (response.statusCode == 200) {
        // Decode the response body
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        // Convert the response into the desired mapping
        Map<int, String> statusMap = Map.fromEntries(jsonList.map((item) {
          return MapEntry<int, String>(
            item['id'] as int,
            item['name'] as String,
          );
        }));

        return statusMap;
      } else {
        throw Exception(
            'Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      //debugPrint("[get_order.dart] | Primary URL got error, error code is: $e");
      return {};
    }
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}