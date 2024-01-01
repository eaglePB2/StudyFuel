import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:studyfuel/Services/api_url.dart';
import 'package:studyfuel/models/partners.dart';

class GetPartnerApi {
  static Future<List<Partner>> getPublicData(String apiUrl) async {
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
        throw 'Status Code is not 200!';
      }
    } catch (e) {
      debugPrint("[get_partner.dart] | Primary URL got error, error code is: $e");
      try {
        http.Response response = await http.get(Uri.parse("$fallbackUrl$apiUrl/view"));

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
          throw 'Status Code is not 200!';
        }
      } catch (e) {
        debugPrint("[get_partner.dart] | Fallback URL got error, error code is: $e");
      }
      return [];
    }
  }
}
