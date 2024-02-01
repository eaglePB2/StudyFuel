import 'package:flutter/material.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/models/food.dart';

class Shop extends ChangeNotifier {
  final List<CartItem> _cart = [];
  List<CartItem> get cart => _cart;

  // Add to cart
  void addToCart(Food foodItem, int qty) {
    for (int i = 0; i < qty; i++) {
      try {
        print(foodItem.id);
        CartItem existingItem =
            _cart.firstWhere((item) => item.name == foodItem.name);
        existingItem.quantity += 1;
        existingItem.totalPrice =
            existingItem.quantity * foodItem.price;
      } catch (e) {
        _cart.add(CartItem(
          id: foodItem.id,
          name: foodItem.name,
          price: foodItem.price,
          product_id: foodItem.id,
          quantity: 1, // set initial quantity to 1 when adding a new item
          totalPrice: foodItem.price,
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

  // Clear all items from the cart
  void clearCart() {
    _cart.clear();
    notifyListeners();
  }
}
