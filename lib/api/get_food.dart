import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/models/food.dart';

class GetFoodApi { 
  static const int maxRetries = 5;

  static Future<List<Food>> getPublicData(String apiUrl) async {
    for (int retry = 1; retry <= maxRetries; retry++) {
      try {
        List<Food> foodList = await getPublicDataWithRetries(apiUrl);
        return foodList;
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

  static Future<List<Food>> getPublicDataWithRetries(String apiUrl) async {
    try {
      http.Response response =
          await http.get(Uri.parse("$url$apiUrl/viewactivated"));

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<dynamic> jsonList = jsonResponse["data"];

        List<Food> foodList = [];

        for (dynamic item in jsonList) {
          Food foodObject = Food.fromJson(item);
          foodList.add(foodObject);
        }

        return foodList;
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

