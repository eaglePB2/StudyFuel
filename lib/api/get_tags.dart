import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/models/food.dart';

class GetFoodApi {
  static const int maxRetries = 5;

  static Future<List<String>> getTagsData() async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        List<String> tagsList = await getTagsDataWithRetries();
        return tagsList;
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

  static Future<List<String>> getTagsDataWithRetries() async {
    try {
      http.Response response =
          await http.get(Uri.parse("${url}products/top10tags"));

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        List<String> tagsList = List<String>.from(jsonList);

        return tagsList;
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
