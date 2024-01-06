class Product {
  final int id;
  final String defaultName;
  final String defaultTags;
  final String defaultDescription;
  final double defaultPrice;
  final String defaultImage;

  const Product({
    required this.id,
    required this.defaultName,
    required this.defaultTags,
    required this.defaultDescription,
    required this.defaultPrice,
    required this.defaultImage,
  });

  // Named constructor to create an Product object from a JSON map
  Product.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        defaultName = json['name'],
        defaultTags = json['tags'],
        defaultDescription = json['description'],
        defaultPrice = double.tryParse(json['price']) ?? 0.0,
        defaultImage = json['capsule_image']; 

  // Convert Product object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': defaultName,
      'tags': defaultTags,
      'description': defaultDescription,
      'price': defaultPrice,
      'image': defaultImage
    };
  }
}