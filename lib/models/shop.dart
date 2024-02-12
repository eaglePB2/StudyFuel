import 'package:flutter/material.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/api/get_cart.dart';
import 'package:studyfuel/models/food.dart';

class Shop extends ChangeNotifier {
  List<CartItem> _cart = [];
  List<CartItem> get cart => _cart;

  // Method to fetch cart data from the API
  Future<void> fetchCartData() async {
    try {
      List<CartItem> apiCart = await GetCartApi.postData();
      _cart = apiCart;
      notifyListeners(); // Notify listeners after updating the cart
    } catch (error) {
      print("Error fetching cart data from API: $error");
    }
  }

  // Add to cart
  void addToCart(Food foodItem, int qty) async {
    try {
      // Add the item to the cart
      for (int i = 0; i < qty; i++) {
        CartItem existingItem = _cart.firstWhere(
          (item) => item.name == foodItem.name,
          orElse: () => CartItem(
            id: foodItem.id,
            name: foodItem.name,
            price: foodItem.price,
            product_id: foodItem.id,
            quantity: 0, // set initial quantity to 0 when adding a new item
            totalPrice: 0,
          ),
        );
        if (existingItem != null) {
          existingItem.quantity += 1;
          existingItem.totalPrice = existingItem.quantity * foodItem.price;
        } else {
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
    } catch (error) {
      print("Error adding item to cart: $error");
    }
  }

  // Remove from cart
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
