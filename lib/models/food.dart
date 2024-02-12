class Food {
  int id;
  int partnerId;
  String name;
  double price;
  String imagePath;
  double rating;
  String description;
  String tags;
  String shopName;
  int quantity;
  String shopAddress;

  Food({
    required this.id,
    required this.partnerId,
    required this.name,
    required this.price, 
    required this.imagePath,
    required this.rating,
    required this.description,
    required this.tags,
    required this.shopName,
    required this.quantity,
    required this.shopAddress,
  });

  // Named constructor to create a Food object from a JSON map
  Food.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        partnerId = json['partner_id'],
        name = json['name'],
        price = double.parse(json['price']),
        imagePath = json['capsule_image'],
        rating = json['rating'].toDouble(),
        description = json['description'] ?? "",
        tags = json['tags'],
        shopName = json['partner']['shop_name'],
        quantity = json['quantity'],
        shopAddress = json['partner']['address'];

  // Convert Food object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id': partnerId,
      'name': name,
      'price': price,
      'imagePath': imagePath,
      'rating': rating,
      'description': description,
      'tags': tags,
      'shopName' : shopName,
      'shopAddress' : shopAddress,
      'quantity' : quantity,
    };
  }
}
