class Food {
  int id;
  int partnerId;
  String name;
  String price;
  String imagePath;
  String rating;
  String description;
  String tags;

  Food({
    required this.id,
    required this.partnerId,
    required this.name,
    required this.price,
    required this.imagePath,
    required this.rating,
    required this.description,
    required this.tags,
  });

  int quantity = 1;

  // Named constructor to create a Food object from a JSON map
  Food.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        partnerId = json['partner_id'],
        name = json['name'],
        price = json['price'].toString(),
        imagePath = json['capsule_image'],
        rating = "0.0",
        description = json['description'] ?? "",
        tags = json['tags'];

        
  // Convert Food object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id': partnerId,
      'name': name,
      'price': double.parse(price),
      'imagePath': imagePath,
      'rating': double.parse(rating),
      'description': description,
      'tags': tags,
    };
  }
}
