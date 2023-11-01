import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_footer.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/models/shop.dart';
import 'package:studyfuel/theme/colors.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  //remove from cart
  void removeFromCart(Food food, BuildContext context) {
    //access to shop
    final shop = context.read<Shop>();

    //remove
    shop.removeFromCart(food);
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
                    final Food food = value.cart[index];

                    // get food name
                    final String foodName = food.name;

                    // get food price
                    final String foodPrice = food.price;

                    // return table
                    return Container(
                      decoration: BoxDecoration(
                          color: primaryColorAlt,
                          borderRadius: BorderRadius.circular(5)),
                      margin:
                          const EdgeInsets.only(left: 20, top: 20, right: 20),
                      child: ListTile(
                        title: Text(
                          foodName,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          foodPrice,
                          style: TextStyle(
                              color: Colors.grey[200],
                              fontWeight: FontWeight.bold),
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.grey[200]),
                          onPressed: () => removeFromCart(food, context),
                        ),
                      ),
                    );
                  }),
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
                Navigator.pop(context);
                Navigator.pushNamed(context, '/menupage');
                break;
            }
          },
        ),
      ),
    );
  }
}
