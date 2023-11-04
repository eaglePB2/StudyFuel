import 'package:flutter/material.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/models/food.dart';

class Shop extends ChangeNotifier {
  //init food menu
  final List<Food> _foodMenu = [
    //alpha food
    Food(
        name: "Alpha",
        price: "7.80",
        imagePath: "assets/products/alpha.png",
        rating: "4.5",
        description: "lorem ipsum"),

    //beta food
    Food(
        name: "Beta",
        price: "8.00",
        imagePath: "assets/products/beta.png",
        rating: "4.33",
        description: "lorem ipsum2"),

    //gamma food
    Food(
        name: "Gamma",
        price: "7.20",
        imagePath: "assets/products/beta.png",
        rating: "4.00",
        description: "lorem ipsum3"),
  ];

  //init customer cart
  //final List<Food> _cart = [];

  //getter
  List<Food> get foodMenu => _foodMenu;
  //List<Food> get cart => _cart;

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
          quantity: qty,
        ));
      }
    }
    notifyListeners();
  }

  //remove from cart
  void removeFromCart(CartItem food) {
    _cart.remove(food);
    notifyListeners();
  }
}
