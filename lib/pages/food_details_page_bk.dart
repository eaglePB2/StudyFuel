import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/models/shop.dart';
import 'package:studyfuel/theme/colors.dart';

class FoodDetailsPage extends StatefulWidget {
  final Food food;
  const FoodDetailsPage({super.key, required this.food});

  @override
  State<FoodDetailsPage> createState() => _FoodDetailsPageState();
}

class _FoodDetailsPageState extends State<FoodDetailsPage> {
  late Food food;

  @override
  void initState() {
    super.initState();
    food = widget.food;
  }

  //init quantity
  int quantityCount = 1;

  //decrement
  void decrementQuantity() {
    setState(() {
      if (quantityCount <= 1) {
        quantityCount = 1;
      } else {
        quantityCount--;
      }
    });
  }

  //increment
  void incrementQuantity() {
    setState(() {
      quantityCount++;
    });
  }

  //Add to Cart
  void addToCart() {
    //add to cart validation

    //get access to shop
    final shop = context.read<Shop>();

    //add to cart
    shop.addToCart(food, quantityCount);

    // notify user it is success!
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
              backgroundColor: primaryColorAlt,
              content: const Text("Your item is added successfully!", style: TextStyle(color: Colors.white),textAlign: TextAlign.center,),
              actions: [
                //ok button
                IconButton(
                    onPressed: () {
                      //first ok is to remove dialog box
                      Navigator.pop(context);

                      //then, go to previous screen.
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.done, color: Colors.white))
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.grey[900],
        ),
        body: Column(children: [
          //list details
          Expanded(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: ListView(
              children: [
                // image
                Image.network(
                  food.imagePath,
                  height: 200,
                  errorBuilder: (BuildContext context, Object exception,
                      StackTrace? stackTrace) {
                    return Image.asset("assets/products/cooking.png", height: 60,);
                  },
                ),

                const SizedBox(height: 25),
                // rating
                Row(
                  children: [
                    //star
                    Icon(
                      Icons.star,
                      color: Colors.yellow[800],
                    ),
                    const SizedBox(width: 10),
                    //rating
                    Text((food.rating).toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 25),
                // name
                Text(
                  food.name,
                  style: GoogleFonts.notoSansMono(fontSize: 28),
                ),

                const SizedBox(height: 25),
                // description
                Text("Description",
                    style: TextStyle(
                      color: Colors.grey[900],
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    )),

                const SizedBox(height: 10),

                Text(food.description,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 2,
                    )),
              ],
            ),
          )),

          //price, quantity, add to cart button
          Container(
              color: primaryColor,
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  //price, quantity
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          "RM ${(food.price * quantityCount).toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          )),
                      Row(
                        children: [
                          // -
                          Container(
                              decoration: BoxDecoration(
                                  color: primaryColorAlt,
                                  shape: BoxShape.circle),
                              child: IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: decrementQuantity,
                              )),

                          // count
                          SizedBox(
                              width: 40,
                              child: Center(
                                child: Text(quantityCount.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    )),
                              )),

                          // +
                          Container(
                              decoration: BoxDecoration(
                                  color: primaryColorAlt,
                                  shape: BoxShape.circle),
                              child: IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: incrementQuantity,
                              )),
                        ],
                      )
                    ],
                  ),

                  const SizedBox(height: 25),

                  //add to cart button
                  CustomButton(label: "Add to Cart", onTap: addToCart),
                ],
              ))
        ]));
  }
}
