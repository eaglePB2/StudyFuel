import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:merchantfuel/Services/api_url.dart';
import 'package:merchantfuel/api/get_usertoken.dart';
import 'package:http/http.dart' as http;

class ActivateProductApi {
  static Future<String> postData(String apiUrl, int status) async {
    Map<String, dynamic> jsonBody = {};
    String? uid = await getUserToken.getFirebaseToken();
    try {
      jsonBody["firebase_token"] = uid;
      jsonBody["product_status_id"] = status;

      final response = await http.post(
        Uri.parse(url + apiUrl),
        body: jsonEncode(jsonBody),
        headers: setHeaders(),
      );

      debugPrint(response.body);

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to delete data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("[delete_product].dart] | Primary URL got error, error code is: $e");
      return "Error";
    }
  }

  static Map<String, String> setHeaders() {
    return {
      'Content-type': 'application/json',
      'Accept': 'application/json',
    };
  }
}

//execute code: 
/*
register() async {
  var data = {
    'name': nameController.text,
  };

  var res = await CallApi().postData(data, 'register');
  var body = json.decode(res.body);
  if(body['success']){
    Navigator.push(
      context, new MaterialPageRoute(builder: (context)=>Placeholder())
    );
  }
}
*/