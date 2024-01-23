import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/models/partners.dart';

class GetPartnerApi {
  static const int maxRetries = 5;

  static Future<List<Partner>> getPublicData(String apiUrl) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        List<Partner> partnerList = await getPublicDataWithRetries(apiUrl);
        return partnerList;
      } catch (e) {
        if (retry == maxRetries) {
          // If this is the last retry, print the error and rethrow
          print('Error after $maxRetries retries: $e');
          rethrow;
        } else {
          await Future.delayed(const Duration(seconds: 2));
          print('Retry $retry failed: $e');
        }
      }
    }

    // This line should not be reached, as either data is returned or an error is rethrown
    throw Exception('Unexpected error occurred');
  }

  static Future<List<Partner>> getPublicDataWithRetries(String apiUrl) async {
    try {
      http.Response response = await http.get(Uri.parse("$url$apiUrl/view"));

      if (response.statusCode == 200) {
        // Parse the JSON response
        Map<String, dynamic> jsonResponse = json.decode(response.body);

        // Extract the "data" key which contains the list
        List<dynamic> jsonList = jsonResponse['data'];

        // Convert the JSON list to a list of Partner objects
        List<Partner> partners =
            jsonList.map((json) => Partner.fromJson(json)).toList();
        return partners;
      } else {
        throw Exception(
          'Failed to load data. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}
