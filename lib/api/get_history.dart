import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:studyfuel/models/partners.dart';

class GetHistoryApi {
  static String url = "http://studyfuel-laravel.test/api/studyfuel/";
  static String fallbackUrl = "http://192.168.1.68:802/api/studyfuel/";

  String getImage() {
    return url;
  }

  static Future<List<Partner>> getPublicData(String apiUrl, String uid) async {
    try {
      http.Response response = await http.get(Uri.parse("$url$apiUrl/index?firebase_token=$uid"));

      print("$url$apiUrl/view completed");
      print("response done.");
      print(response.body);

      if (response.statusCode == 200) {
        // Parse the JSON response
        List<dynamic> jsonList = json.decode(response.body);
        print("decode done.");

        // Convert the JSON list to a list of Partner objects
        List<Partner> partners =
            jsonList.map((json) => Partner.fromJson(json)).toList();
        print("mapping done.");
        return partners;
      } else {
        throw 'Status Code is not 200!';
      }
    } catch (e) {
      print("Primary URL got error: ");
      print(e);
      try {
        http.Response response = await http.get(Uri.parse("$fallbackUrl$apiUrl/view"));

        print("$fallbackUrl$apiUrl/view completed");
        print("response done.");
        print(response.body);

        if (response.statusCode == 200) {
          // Parse the JSON response
          List<dynamic> jsonList = json.decode(response.body);
          print("decode done.");

          // Convert the JSON list to a list of Partner objects
          List<Partner> partners =
              jsonList.map((json) => Partner.fromJson(json)).toList();
          print("mapping done.");
          return partners;
        } else {
          throw 'Status Code is not 200!';
        }
      } catch (e) {
        print("Error code is: ");
        print(e);
      }
      return [];
    }
  }
}

//Execute Code:

/*
class AllFoodState extends State<AllFood> {
  var foods = <FoodInfo>[];

  @override
  void initState() {
    getFoods();
    super.initState();
  }

  getFoods(){
    GetApi().getPublicData('products/view').then((response){
      Iterable list = json.decode(response.body);
      foods = list.map((model)=>FoodInfo.fromJson(model)).toList();
    });
  }
}
*/

/// Class Format:
/*
class Partner{
  int id=0;
  String title=""
  double price=""
  Partner(int id, String title...){
    this.id=id;
    this.title=title;
    ...
  }

  FoodInfo.fromJson(Map json):
    id = json['id'],
    title=json['title],
    ...
    ...;
  };
*/

/// View Mode:
/*
child: Column(
  children: foods.map((Partner){
    return GestureDetector( //Optional?

    );
  }).toList();
),
 */
