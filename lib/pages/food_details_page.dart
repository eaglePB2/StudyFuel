import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:studyfuel/api/create_cart.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/models/partners.dart';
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
  int quantityCount = 1;

  @override
  void initState() {
    super.initState();
    food = widget.food;
  }

  void decrementQuantity() {
    setState(() {
      if (quantityCount > 1) {
        quantityCount--;
      }
    });
  }

  void incrementQuantity() {
    setState(() {
      if (quantityCount < food.quantity) {
        quantityCount++;
      }
    });
  }

  void addToCart() async {
    final shop = context.read<Shop>();
    shop.addToCart(food, quantityCount);

    // Add your API call here
    //api to add cart
    // Assuming CreateCartApi is a class
    CreateCartApi createCartApi = CreateCartApi();

    // Assuming your API call returns a response
    var response =
        await createCartApi.postData(food.id, food.name, quantityCount);

    // Check if the API call was successful
    if (response.statusCode == 200) {
      var responseData = json.decode(response.body);

      if (responseData["success"]) {
        // notify user it is success!
        // ignore: use_build_context_synchronously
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

                  Navigator.pop(context);

                  Navigator.pop(context);

                  Navigator.pushNamed(context, '/basepage');
                },
                icon: const Icon(Icons.done, color: Colors.white),
              ),
            ],
          ),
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
              "Error: ${responseData["message"]}",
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
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
        );
      }
    } else {
      // Handle the case where the API call was not successful
      print("Error: ${response.statusCode}");
    }
  }

  Widget buildAppBar() {
    return AppBar(
      backgroundColor: primaryColorAlt,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: const Row(
        children: [
          Expanded(
            child: Text(
              'Food Detail',
              style: TextStyle(
                color: Colors.white, // Adjust text color as needed
                fontSize: 18, // Adjust font size as needed
                fontWeight: FontWeight.bold, // Adjust font weight as needed
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildImageSection() {
    return Positioned(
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
    );
  }

  Widget buildContentSection() {
    return Positioned.fill(
      top: 280,
      child: Container(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
        width: MediaQuery.of(context).size.width,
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
                Expanded(
                  child: Text(
                    food.name,
                    style: GoogleFonts.notoSansMono(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: primaryColorAlt,
                    ),
                    overflow: TextOverflow.visible,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.store, color: primaryColorAlt),
                const SizedBox(width: 5),
                Text(
                  food.shopName,
                  style: const TextStyle(color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.location_on, color: primaryColorAlt),
                const SizedBox(width: 5),
                Text(
                  food.shopAddress,
                  style: const TextStyle(color: Colors.black),
                ),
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
                        style: const TextStyle(color: unselectedLabelColor)),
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
    );
  }

  Widget buildBottomSection() {
    return Positioned(
      bottom: 0,
      child: Container(
        color: primaryColor,
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "RM ${(food.price * quantityCount).toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: primaryColorAlt,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        color: primaryColorAlt,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: decrementQuantity,
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: Center(
                        child: Text(
                          quantityCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        color: primaryColorAlt,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: incrementQuantity,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(label: "Add to Cart", onTap: addToCart),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(
            kToolbarHeight), // or another height if needed
        child: buildAppBar(),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  buildImageSection(),
                  buildContentSection(),
                ],
              ),
            ),
          ),
          buildBottomSection(),
        ],
      ),
    );
  }
}
