class Product {
  final int id;
  final String defaultName;
  final String defaultTags;
  final String defaultDescription;
  final double defaultPrice;
  final String defaultImage;
  final int defaultQuantity;
  final int defaultProductStatus;

  const Product({
    required this.id,
    required this.defaultName,
    required this.defaultTags,
    required this.defaultDescription,
    required this.defaultPrice,
    required this.defaultImage,
    required this.defaultQuantity,
    required this.defaultProductStatus,
  });

  // Named constructor to create an Product object from a JSON map
  Product.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        defaultName = json['name'],
        defaultTags = json['tags'],
        defaultDescription = json['description'],
        defaultQuantity = json['quantity'] is String
          ? int.tryParse(json['quantity'] ?? '0') ?? 0
          : json['quantity'] ?? 0,
        defaultPrice = double.tryParse(json['price']) ?? 0.0,
        defaultImage = json['capsule_image'],
        defaultProductStatus = json['product_status']['id']; 

  // Convert Product object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': defaultName,
      'tags': defaultTags,
      'description': defaultDescription,
      'quantity': defaultQuantity,
      'price': defaultPrice,
      'image': defaultImage,
      'status': defaultProductStatus,
    };
  }
}