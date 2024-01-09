import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:merchantfuel/Services/api_url.dart';
import 'package:merchantfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;
import 'package:merchantfuel/models/product.dart';

class GetProductApi {
  static Future<List<Product>> postData(String apiUrl) async {
    String? uid = await getUserToken.getFirebaseToken();
    try {
      final response = await http.post(
        Uri.parse(url + apiUrl),
        body: jsonEncode({"firebase_token": uid}),
        headers: setHeaders(),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        // Parse the 'data' field and convert it to a Partner object
        //Partner partner = Partner.fromJson(jsonResponse["data"]);

       List<Product> products = (jsonResponse["data"]["products"] as List).map((productJson) => Product.fromJson(productJson as Map<String, dynamic>)).toList();
      //List<Product> products = jsonResponse["data"]["products"].toList(); 

        // Return the list of products from the Partner object
        return products; 
      } else { 
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("[get_product.dart] | Primary URL got error: $e");
      return [];
    }
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}