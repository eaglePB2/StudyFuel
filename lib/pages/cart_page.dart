import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:studyfuel/api/check_cart.dart';
import 'package:studyfuel/api/get_cart.dart';
import 'package:studyfuel/api/remove_cart.dart';
import 'package:studyfuel/api/update_cart.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/models/shop.dart';
import 'package:studyfuel/theme/colors.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> cart = [];
  bool isLoading = false; // Track loading state

  @override
  void initState() {
    super.initState();
    fetchDataFromApi();
  }

  Future<void> fetchDataFromApi() async {
    try {
      setState(() {
        isLoading = true; // Set loading state to true when fetching starts
      });
      List<CartItem> apiCart = await GetCartApi.postData();

      setState(() {
        cart = apiCart;
        isLoading = false; // Set loading state to false when fetching ends
      });
    } catch (error) {
      setState(() {
        isLoading = false; // Set loading state to false in case of error
      });
      print("Error fetching data from API: $error");
    }
  }

  // Remove from cart
  void removeFromCart(CartItem food, BuildContext context) async {
    // Access the shop
    final shop = context.read<Shop>();

    // Remove the item from the cart
    shop.removeFromCart(food);

    RemoveCartApi removeCartApi = RemoveCartApi();
    await removeCartApi.postData(food.id);
    fetchDataFromApi();
  }

  //init quantity
  int quantityCount = 1;

  @override
  Widget build(BuildContext context) {
    void incrementQuantity(String foodName) async {
      // Find the cart item in the list
      CartItem cartItem = cart.firstWhere((item) => item.name == foodName);

      setState(() {
        // Update quantity and total price
        cartItem.quantity += 1;
        cartItem.totalPrice = cartItem.quantity * cartItem.price;
      });

      UpdateCartApi updateCartApi = UpdateCartApi();
      await updateCartApi.postData(cartItem.id, cartItem.quantity);

      fetchDataFromApi();
    }

    void decrementQuantity(String foodName) async {
      // Find the cart item in the list
      CartItem cartItem = cart.firstWhere((item) => item.name == foodName);

      setState(() {
        // Ensure quantity is greater than 0 before decrementing
        if (cartItem.quantity > 1) {
          // Update quantity and total price
          cartItem.quantity -= 1;
          cartItem.totalPrice = cartItem.quantity * cartItem.price;
        }
      });

      UpdateCartApi updateCartApi = UpdateCartApi();
      await updateCartApi.postData(cartItem.id, cartItem.quantity);

      fetchDataFromApi();
    }

    // Helper method to calculate the total price
    double calculateTotalPrice(List<CartItem> cart) {
      double total = 0;
      for (final CartItem food in cart) {
        total += food.price * food.quantity;
      }
      return total;
    }

    return Consumer<Shop>(
      builder: (context, value, child) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("My Cart"),
          elevation: 0,
          backgroundColor: primaryColorAlt,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await fetchDataFromApi();
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: isLoading // Show loading indicator if isLoading is true
                  ? Center(child: CircularProgressIndicator())
                  : cart.isEmpty
                      ? Center(child: Text('Your cart is empty'))
                      : ListView.builder(
                          itemCount: cart.length,
                          itemBuilder: (context, index) {
                            final CartItem cartItem = cart[index];
                            return Column(
                              children: [
                                ListTile(
                                  title: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          cartItem.name.length > 20
                                              ? '${cartItem.name.substring(0, 20)}...' // Display first 100 characters followed by ellipsis
                                              : cartItem.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove,
                                                color: Colors.black),
                                            onPressed: () => decrementQuantity(
                                                cartItem.name),
                                          ),
                                          Text(
                                            cartItem.quantity.toString(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add,
                                                color: Colors.black),
                                            onPressed: () => incrementQuantity(
                                                cartItem.name),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  subtitle: Text(
                                      'RM ${cartItem.totalPrice?.toStringAsFixed(2)}'),
                                  trailing: Column(
                                    children: [
                                      IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () => {
                                                removeFromCart(
                                                    cartItem, context),
                                                setState(() {}),
                                              }),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
            ),
            // Horizontal Line
            Divider(color: Colors.grey[800], thickness: 1),

            // Total Price
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    "RM ${calculateTotalPrice(cart).toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            // Pay
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: CustomButton(
                label: "Pay Now   >",
                onTap: () async {
                  CheckCartApi checkCartApi = CheckCartApi();
                  var response = await checkCartApi.postData();
                  if (response.statusCode == 200) {
                    var responseData = json.decode(response.body);

                    if (responseData["success"]) {
                      // notify user it is success!
                      // ignore: use_build_context_synchronously
                      Navigator.pushNamed(
                        context,
                        '/checkoutpage',
                        arguments: {
                          'cart': cart,
                          'grand_total':
                              calculateTotalPrice(cart).toStringAsFixed(2)
                        },
                      );
                    } else {
                      // Handle the error
                      // ignore: use_build_context_synchronously
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => AlertDialog(
                          backgroundColor: primaryColorAlt,
                          content: Text(
                            "Error: \n${responseData["message"]}"
                                .split('.')
                                .join('.\n'),
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          actions: [
                            //ok button
                            IconButton(
                              onPressed: () {
                                // Remove the dialog box
                                Navigator.pop(context);
                              },
                              icon:
                                  const Icon(Icons.close, color: Colors.white),
                            ),
                          ],
                        ),
                      );
                    }
                  } else {
                    // Handle the case where the API call was not successful
                    print("Error: ${response.statusCode}");
                  }
                },
                // Disable the button if the total price is 0
                disabled: calculateTotalPrice(cart) == 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
