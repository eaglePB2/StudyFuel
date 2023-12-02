import 'package:http/http.dart' as http;

class GetApi{
  String url = "";

  /// This function is used to grab image, and simply return it.
  getImage(){
    return url;
  }

  ///This function is used to get json data.
  getPublicData(apiUrl) async {
    http.Response response = await http.get(Uri.parse(url + apiUrl));
    try {
      if (response.statusCode == 200){
        return response;
      } else {
        throw 'Status Code is not 200!';
      }
    }
    catch (e) {
      print(e);
      return 'failed';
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
    GetApi().getPublicData('getrecent').then((response){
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
