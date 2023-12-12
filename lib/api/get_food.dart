import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/models/food.dart';

class GetFoodApi {
  static Future<List<Food>> getPublicData(String apiUrl) async {
    try {
      http.Response response = await http.get(Uri.parse("$url$apiUrl/view"));
      if (response.statusCode == 200) {
        List<dynamic> jsonList = json.decode(response.body);
        List<Food> foods = jsonList.map((json) => Food.fromJson(json)).toList();
        return foods;
      } else {
        throw 'Status Code is not 200!';
      }
    } catch (e) {
      debugPrint("[get_food.dart] | Primary URL got error, error code is: $e");
      try {
        http.Response response =
            await http.get(Uri.parse("$fallbackUrl$apiUrl/view"));

        if (response.statusCode == 200) {
          List<dynamic> jsonList = json.decode(response.body);
          List<Food> foods =
              jsonList.map((json) => Food.fromJson(json)).toList();
          return foods;
        } else {
          throw 'Status Code is not 200!';
        }
      } catch (e) {
        debugPrint("[get_food.dart] | Fallback URL got error, error code is: $e");
      }

      return [];
    }
  }
}