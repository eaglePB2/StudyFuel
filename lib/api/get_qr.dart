import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:merchantfuel/Services/api_url.dart';
import 'package:merchantfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;

class GetQR {
  static Future<Map<String, dynamic>> getDataWithRetries(String apiUrl, int id) async {
    const int maxRetries = 5;
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        Map<String, dynamic> orderItemsList = await getData(apiUrl, id);
        return orderItemsList;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          debugPrint('Error after $maxRetries retries: $e');
          rethrow;
        } else {
          await Future.delayed(const Duration(seconds: 2));
          debugPrint('Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }

  static Future<Map<String, dynamic>> getData(String apiUrl, int id) async {
    String? uid = await getUserToken.getFirebaseToken();

    try {
      //debugPrint("URL: " '${url + apiUrl}/$id/show');

      final response = await http.post(
        Uri.parse('${url + apiUrl}/$id/getRandomCode'),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print(response.body);
        final dataForQRCode =
            responseData['data']; // Adjust based on your API response

        return dataForQRCode;
      } else {
        throw Exception(
          'Failed to load data. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}
