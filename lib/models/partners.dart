// ignore_for_file: prefer_typing_uninitialized_variables

class Partner {
  int id;
  String phoneNumber;
  String partnerName;
  String shopEmail;
  String partnerImage;
  String shopName;
  String address;
  String tags;
  List<Day> days;

  Partner({
    required this.id,
    required this.phoneNumber,
    required this.partnerName,
    required this.shopEmail,
    required this.partnerImage,
    required this.shopName,
    required this.address,
    required this.tags,
    required this.days,
  });

  factory Partner.fromJson(Map<String, dynamic> json) {
    return Partner(
      id: json['id'],
      phoneNumber: json['phone'] ?? "None",
      partnerName: json['partner_name'] ?? "Partner Not found",
      shopEmail: json['shop_email'] ?? "Email Not found",
      partnerImage: json['partner_image'] ?? "Image Not found",
      shopName: json['shop_name'] ?? "Shop Name Not found",
      address: json['address'] ?? "Location Not found",
      tags: json['tags'] ?? "Tags Not found",
      days: List<Day>.from(json['days'].map((day) => Day.fromJson(day))),
    );
  }

  // Convert Partner object to JSON-serializable map
  Map<String, dynamic> toJson() {
    return {
      'id' : id,
      'phone': phoneNumber,
      'name' : shopName,
      'shopEmail' : shopEmail,
      'headerImage' : partnerImage,
      'tags' : tags,
      'owner' : partnerName,
      'location' : address,
      'days': days.map((day) => day.toJson()).toList(),
    };
  }
}

class Day {
  int id;
  int partnerId;
  int isSunday;
  int isMonday;
  int isTuesday;
  int isWednesday;
  int isThursday;
  int isFriday;
  int isSaturday;

  Day({
    required this.id,
    required this.partnerId,
    required this.isSunday,
    required this.isMonday,
    required this.isTuesday,
    required this.isWednesday,
    required this.isThursday,
    required this.isFriday,
    required this.isSaturday,
  });

  factory Day.fromJson(Map<String, dynamic> json) {
    return Day(
      id: json['id'],
      partnerId: json['partner_id'],
      isSunday: json['is_sunday'],
      isMonday: json['is_monday'],
      isTuesday: json['is_tuesday'],
      isWednesday: json['is_wednesday'],
      isThursday: json['is_thursday'],
      isFriday: json['is_friday'],
      isSaturday: json['is_saturday'],
    );
  }

  Map<String, dynamic> toJson(){
    return {
      'id': id,
      'partnerId': partnerId,
      'isSunday': isSunday,
      'isMonday': isMonday,
      'isTuesday': isTuesday,
      'isWednesday': isWednesday,
      'isThursday': isThursday,
      'isFriday': isFriday,
      'isSaturday': isSaturday,
    };
  }
}
