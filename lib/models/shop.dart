import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/models/food.dart';

class Shop extends ChangeNotifier {
  List<Food> _foodMenu = [];
  List<Food> get foodMenu => _foodMenu;

  final List<CartItem> _cart = [];
  List<CartItem> get cart => _cart;

  // Add to cart
  void addToCart(Food foodItem, int qty) {
    print(qty);
    for (int i = 0; i < qty; i++) {
      try {
        CartItem existingItem =
            _cart.firstWhere((item) => item.name == foodItem.name);
        existingItem.quantity += 1;
      } catch (e) {
        _cart.add(CartItem(
          name: foodItem.name,
          price: double.parse(foodItem.price),
<<<<<<< Updated upstream
          quantity: qty,
=======
          quantity: 1, // set initial quantity to 1 when adding a new item
>>>>>>> Stashed changes
        ));
      }
    }
    notifyListeners(); // Notify listeners after updating the cart
  }

  //remove from cart
  void removeFromCart(CartItem food) {
    _cart.remove(food);
    notifyListeners();
  }

  // Load food menu from JSON
  void loadFoodMenuFromJson(String jsonStr) {
    print("JSON String: $jsonStr");
    try {
      List<dynamic> jsonData = json.decode(jsonStr);
      print("JSON Data: $jsonData");
      if (jsonData.isNotEmpty) {
        _foodMenu = jsonData.map((data) => Food.fromJson(data)).toList();
        print("FoodMenu loaded successfully");
        notifyListeners();
      } else {
        print("JSON data is empty");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
    }
  }
}
