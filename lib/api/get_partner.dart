import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:merchantfuel/Services/api_url.dart';
import 'package:merchantfuel/api/get_usertoken.dart';

class PartnerApi {
  static const int maxRetries = 5;

  static Future<Map<String, dynamic>> getPartnerData(String apiUrl) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        String? uid = await getUserToken.getFirebaseToken();
        final response = await http.post(
          Uri.parse(url + apiUrl),
          body: jsonEncode({"firebase_token": uid}),
          headers: setHeaders(),
        );

        if (response.statusCode == 200) {
          return json.decode(response.body);
        } else {
          if (retry < maxRetries) {
            // Retry after a short delay
            await Future.delayed(const Duration(seconds: 2));
          } else {
            throw Exception(
                'Failed to load data. Status code: ${response.statusCode}');
          }
        }
      } catch (e) {
        debugPrint(
            "[get_partner.dart] | Primary URL got error, error code is: $e");

        if (retry == maxRetries) {
          print('Error after $maxRetries retries: $e');
          rethrow;
        } else {
          await Future.delayed(const Duration(seconds: 2));
        }
      }
    }

    throw Exception('Exceeded maximum retries');
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}
