class Food {
  String name;
  String price;
  String imagePath;
  String rating;
  String description;

  Food({
    required this.name,
    required this.price,
    required this.imagePath,
    required this.rating,
    required this.description,
  });

  int quantity = 1;

  // Named constructor to create a Food object from a JSON map
  Food.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        price = json['price'].toString(),
        imagePath = json['imagePath'],
        rating = json['rating'].toString(),
        description = json['description'];
        
  // Convert Food object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': double.parse(price),
      'imagePath': imagePath,
      'rating': double.parse(rating),
      'description': description,
    };
  }
}
