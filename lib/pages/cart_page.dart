import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_footer.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/models/shop.dart';
import 'package:studyfuel/theme/colors.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  //remove from cart
  void removeFromCart(CartItem food, BuildContext context) {
    //access to shop
    final shop = context.read<Shop>();

    //remove
    shop.removeFromCart(food);
  }

  //init quantity
  int quantityCount = 1;

  //init quantity map
  Map<String, int> quantityMap = {};

  //decrement
  void decrementQuantity(String foodName) {
    setState(() {
      if (quantityMap.containsKey(foodName) && quantityMap[foodName]! > 1) {
        quantityMap[foodName] = (quantityMap[foodName] ?? 0) - 1;
      }
    });
  }

  //increment
  void incrementQuantity(String foodName) {
    setState(() {
      quantityMap[foodName] = (quantityMap[foodName] ?? 0) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Shop>(
      builder: (context, value, child) => Scaffold(
        backgroundColor: Colors.grey[300],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("My Cart"),
          elevation: 0,
          backgroundColor: primaryColorAlt,
        ),
        body: Column(
          children: [
            //Customer Cart
            Expanded(
              child: ListView.builder(
                itemCount: value.cart.length,
                itemBuilder: (context, index) {
                  // get food from cart
                  final CartItem food = value.cart[index];

                  // get food name
                  final String foodName = food.name;

                  // get food price
                  final String foodPrice = food.price.toString();

                  // get quantity for the specific item
                  final int quantityCount = quantityMap[foodName] ?? 1;

                  // return table
                  return Container(
                    decoration: BoxDecoration(
                      color: primaryColorAlt,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    margin: const EdgeInsets.only(left: 20, top: 20, right: 20),
                    child: ListTile(
                      title: Row(
                        children: [
                          Text(
                            foodName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(
                              width:
                                  10), // Add spacing between quantity and name
                          Row(
                            children: [
                              IconButton(
                                icon:
                                    Icon(Icons.remove, color: Colors.grey[200]),
                                onPressed: () => decrementQuantity(foodName),
                              ),
                              Text(
                                quantityCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.add, color: Colors.grey[200]),
                                onPressed: () => incrementQuantity(foodName),
                              ),
                            ],
                          ),
                        ],
                      ),
                      subtitle: Text(
                        "RM ${(double.parse(foodPrice) * quantityCount).toStringAsFixed(2)}", // Adjust price based on quantity
                        style: TextStyle(
                          color: Colors.grey[200],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.grey[200]),
                        onPressed: () => removeFromCart(food, context),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Pay
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: CustomButton(label: "Pay Now   >", onTap: () {}),
            ),
          ],
        ),
        bottomNavigationBar: CustomBottomNavigationBar(
          selectedIndex: 2, // Set the default selected index
          onTabChange: (index) {
            print(index);
            switch (index) {
              case 0:
                Navigator.pushReplacementNamed(context, '/menupage');
                break;
              case 3:
                Navigator.pushReplacementNamed(context, '/profilepage');
                break;
            }
          },
        ),
      ),
    );
  }
}
