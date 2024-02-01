import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/api/create_cart.dart';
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
      if (quantityCount >= food.quantity) {
        quantityCount = food.quantity;
      } else {
        quantityCount++;
      }
    });
  }

  //Add to Cart
  void addToCart() async {
    //add to cart validation

    //get access to shop
    final shop = context.read<Shop>();

    //add to cart
    shop.addToCart(food, quantityCount);

    //api to add cart
    // Assuming CreateCartApi is a class
    CreateCartApi createCartApi = CreateCartApi();
    await createCartApi.postData(food.id, food.name, quantityCount);

    // notify user it is success!
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
              backgroundColor: primaryColorAlt,
              content: const Text(
                "Your item is added successfully!",
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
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
        body: SizedBox(
          width: double.maxFinite,
          height: double.maxFinite,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                child: Container(
                  width: double.maxFinite,
                  height: 280,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(food.imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: (food.imagePath.isNotEmpty)
                    ? Container() // No error image needed if there's a valid image path
                    : Image.asset(
                        "assets/products/cooking.png",
                      ),
              ),
              Positioned(
                top: 250,
                child: Container(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
                  width: MediaQuery.of(context).size.width,
                  height: 500,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            food.name,
                            style: GoogleFonts.notoSansMono(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryColorAlt,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: primaryColorAlt),
                          const SizedBox(width: 5),
                          Text(food.shopName, style: const TextStyle(color: Colors.black),),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Wrap(
                                children: List.generate(5, (index) {
                                  return Icon(
                                    (index < food.rating.floor())
                                        ? Icons.star
                                        : (food.rating % 1 != 0)
                                            ? Icons.star_half
                                            : Icons.star_outline,
                                    color: Colors.yellow[800],
                                  );
                                }),
                              ),
                              const SizedBox(width: 5),
                              Text("(${food.rating.toString()})",
                                  style: const TextStyle(
                                      color: unselectedLabelColor)),
                            ],
                          ),
                          food.quantity < 10
                              ? Text("${food.quantity.toString()} stocks left!",
                                  style: const TextStyle(color: Colors.red))
                              : const SizedBox(),
                        ],
                      ),
                      const SizedBox(height: 5),
                      const Divider(thickness: 2),
                      const SizedBox(height: 5),
                      Text("Description",
                          style: TextStyle(
                            color: Colors.grey[900],
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          )),
                      Text(food.description,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            height: 2,
                          )),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Container(
                    color: primaryColor,
                    width: MediaQuery.of(context).size.width,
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
                                  color: primaryColorAlt,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                )),
                            Row(
                              children: [
                                // -
                                Container(
                                    decoration: const BoxDecoration(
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
                                    decoration: const BoxDecoration(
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

                        const SizedBox(height: 20),

                        //add to cart button
                        CustomButton(label: "Add to Cart", onTap: addToCart),
                      ],
                    )),
              )
            ],
          ),
        ));
  }
}
