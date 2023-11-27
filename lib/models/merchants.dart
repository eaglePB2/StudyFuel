// ignore_for_file: prefer_typing_uninitialized_variables

class Merchant {
  String name;
  String headerImage;
  var operatingTimeStart;
  var operatingTimeEnd;
  String owner;
  String location;
  double rating;
  String description;

  Merchant({
    required this.name,
    required this.headerImage,
    required this.operatingTimeStart,
    required this.operatingTimeEnd,
    required this.owner,
    required this.location,
    required this.rating,
    required this.description,
  });

  int quantity = 1;

  // Named constructor to create a Merchant object from a JSON map
  Merchant.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        headerImage = json['header_image'],
        operatingTimeStart = json['operating_time_start'],
        operatingTimeEnd = json['operating_time_end'],
        owner = json['owner'],
        location = json['location'],
        rating = json['rating'].toDouble(),
        description = json['description'];
        
  // Convert Merchant object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'name' : name,
      'headerImage' : headerImage,
      'operatingTimeStart' : operatingTimeStart,
      'operatingTimeEnd' : operatingTimeEnd,
      'owner' : owner,
      'location' : location,
      'rating' : rating,
      'description' : description,
    };
  }
}
