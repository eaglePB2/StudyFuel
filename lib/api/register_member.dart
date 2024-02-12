import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart'; // Import your API URL file here
import 'package:studyfuel/api/get_usertoken.dart'; // Import the file where you get the user token

class RegisterApi {
  static const int maxRetries = 5;

  Future<http.Response> registerMember() async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        http.Response result = await registerMemberWithRetries();
        return result;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          debugPrint(
              '[register_api.dart] | Error after $maxRetries retries: $e');
          rethrow;
        } else {
          debugPrint('Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }

  Future<http.Response> registerMemberWithRetries() async {
    try {
      String? userToken = await getUserToken.getFirebaseToken();
      final response = await http.post(
        Uri.parse('${url}member/register'),
        body: json.encode({
          'firebase_token': userToken,
        }),
        headers: setHeaders(),
      );
      return response;
    } catch (e) {
      debugPrint(
          "[register_api.dart] | Primary URL got error, error code is: $e");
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
