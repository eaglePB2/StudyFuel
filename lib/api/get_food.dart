import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:studyfuel/models/food.dart';

class GetFoodApi {
  static String url = "https://studyfuel-laravel.test/api/studyfuel/";
  static String fallbackUrl = "http://192.168.1.68:802/api/studyfuel/";

  String getImage() {
    return url;
  }

  static Future<List<Food>> getPublicData(String apiUrl) async {
    try {
      http.Response response = await http.get(Uri.parse("$url$apiUrl/view"));

      if (response.statusCode == 200) {
        // Parse the JSON response
        List<dynamic> jsonList = json.decode(response.body);
        print("decode done.");

        // Convert the JSON list to a list of Food objects
        List<Food> foods = jsonList.map((json) => Food.fromJson(json)).toList();
        print("mapping done.");
        return foods;
      } else {
        throw 'Status Code is not 200!';
      }
    } catch (e) {
      print("Primary URL got error: ");
      print(e);
      try {
        http.Response response =
            await http.get(Uri.parse("$fallbackUrl$apiUrl/view"));

        if (response.statusCode == 200) {
          // Parse the JSON response
          List<dynamic> jsonList = json.decode(response.body);
          print("decode done.");

          // Convert the JSON list to a list of Food objects
          List<Food> foods =
              jsonList.map((json) => Food.fromJson(json)).toList();
          print("mapping done.");
          return foods;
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
class Food{
  int id=0;
  String title=""
  double price=""
  Food(int id, String title...){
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
  children: foods.map((food){
    return GestureDetector( //Optional?

    );
  }).toList();
),
 */
