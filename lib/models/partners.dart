// ignore_for_file: prefer_typing_uninitialized_variables

class Partner {
  int id;
  String name;
  String headerImage;
  var operatingTimeStart;
  var operatingTimeEnd;
  String owner;
  String location;
  String description;

  Partner({
    required this.id,
    required this.name,
    required this.headerImage,
    required this.operatingTimeStart,
    required this.operatingTimeEnd,
    required this.owner,
    required this.location,
    required this.description,
  });

  int quantity = 1;

  // Named constructor to create a Partner object from a JSON map
  Partner.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        name = json['shop_name'] ?? "",
        headerImage = json['partner_image'] ?? "assets/partners/alfa.png",
        operatingTimeStart = "08:00 am" ?? "",
        operatingTimeEnd = "3:00 pm" ?? "",
        owner = json['partner_name'] ?? "",
        location = json['address'] ?? "",
        description = json['tags'] ?? "";
        
  // Convert Partner object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'name' : name,
      'headerImage' : headerImage,
      'operatingTimeStart' : operatingTimeStart,
      'operatingTimeEnd' : operatingTimeEnd,
      'owner' : owner,
      'location' : location,
      'description' : description,
    };
  }
}
