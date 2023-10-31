import 'package:flutter/material.dart';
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
        description: "lorem ipsum"
        ),

    //beta food
    Food(
        name: "Beta",
        price: "8.00",
        imagePath: "assets/products/beta.png",
        rating: "4.33",
        description: "lorem ipsum2"
        ),
    
    //gamma food 
    Food(
        name: "Gamma",
        price: "7.20",
        imagePath: "assets/products/beta.png",
        rating: "4.00",
        description: "lorem ipsum3"
        ),
  ];

  //init customer cart
  final List<Food> _cart = [];

  //getter
  List<Food> get foodMenu => _foodMenu;
  List<Food> get cart => _cart;

  //add to cart
  void addToCart(Food foodItem, int quantity){
    for (int i = 0; i < quantity; i++){
      _cart.add(foodItem);
    }
    notifyListeners();
  }

  //remove from cart
  void removeFromCart(Food food){
    _cart.remove(food);
    notifyListeners();
  }
}