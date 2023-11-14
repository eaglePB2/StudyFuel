import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "package:provider/provider.dart";
import "package:studyfuel/components/custom_button.dart";
import "package:studyfuel/components/food_tile.dart";
import "package:studyfuel/models/food.dart";
import "package:studyfuel/models/shop.dart";
import "package:studyfuel/pages/food_details_page.dart";
import "package:studyfuel/theme/colors.dart";
import 'dart:convert';
import 'package:flutter/services.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  //navigation
  void navigateToFoodDetails(int index) async {
  // Load the list of foods from JSON
  List<Food> foods = await loadFoodsFromJson();

  // Check if the index is valid
  if (index >= 0 && index < foods.length) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodDetailsPage(
          food: foods[index],
        ),
      ),
    );
  } else {
    print("Invalid index: $index");
  }
}

  @override
  Widget build(BuildContext context) {
    // get menu from the shop
    final shop = context.read<Shop>();
    final foodMenu = shop.foodMenu;
    return Scaffold(
      backgroundColor: Colors.grey[300],
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey[900],
        elevation: 0,
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Study',
                style:
                    GoogleFonts.bebasNeue(fontSize: 32, color: primaryColorAlt),
              ),
              TextSpan(
                text: 'Fuel',
                style: GoogleFonts.bebasNeue(fontSize: 32, color: primaryColor),
              ),
            ],
          ),
        ),
        actions: [
          // cart button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Sign out the user
              try {
                await FirebaseAuth.instance.signOut();
                // Navigate to the cart page after successful logout
                Navigator.pushNamed(context, '/authpage');
              } catch (e) {
                print("Error logging out: $e");
                // Handle error, if any
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // banner
            Container(
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 25),
              padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // message
                      Text('First Launch on StudyFuel!',
                          style: GoogleFonts.bebasNeue(fontSize: 20)),

                      const SizedBox(height: 20),

                      // redeem button
                      CustomButton(label: "More Details", onTap: () {}),
                      // image
                      // Image.asset('assets/launcher.png',
                      //   height: 1,
                      // ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.grey),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.grey),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Add your onTap function here
                      // This function will be executed when the icon is tapped
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // menu list
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Text("Food Menu",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                        fontSize: 18,
                      )),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // SizedBox(
            //   height: 250,
            //   child: ListView.builder(
            //     padding: const EdgeInsets.only(right: 25),
            //     scrollDirection: Axis.horizontal,
            //     itemCount: foodMenu.length,
            //     itemBuilder: (context, index) => FoodTile(
            //       food: foodMenu[index],
            //       onTap: () => navigateToFoodDetails(index),
            //     ),
            //   ),
            // ),

            // const SizedBox(height: 25),

            SizedBox(
              height: 250,
              child: FutureBuilder<List<Food>>(
                future: loadFoodsFromJson(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    List<Food>? foods = snapshot.data;

                    if (foods != null && foods.isNotEmpty) {
                      return ListView.builder(
                        padding: const EdgeInsets.only(right: 25),
                        scrollDirection: Axis.horizontal,
                        itemCount: foods.length,
                        itemBuilder: (context, index) => FoodTile(
                          food: foods[index],
                          onTap: () => navigateToFoodDetails(index),
                        ),
                      );
                    } else {
                      return const Center(child: Text('No data available.'));
                    }
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text('Error loading data: ${snapshot.error}'));
                  } else {
                    return const Center(child: CircularProgressIndicator());
                  }
                },
              ),
            ),

            const SizedBox(height: 25),

            // popular food
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      //image
                      Image.asset('assets/favors/alfa.png', height: 60),

                      const SizedBox(width: 20),

                      //name, price
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //name
                            Text(
                              "Alfa Dish",
                              style: GoogleFonts.notoSansMono(fontSize: 18),
                            ),
                            const SizedBox(height: 10),

                            //price
                            const Text('RM XX.XX'),
                          ]),
                    ],
                  ),
                  //heart
                  Icon(
                    Icons.favorite_outline,
                    color: Colors.red[300],
                    size: 28,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<List<Food>> loadFoodsFromJson() async {
    // Load the JSON file
    String jsonString = await rootBundle.loadString('assets/json/item.json');

    // Parse the JSON
    final jsonData = json.decode(jsonString);

    // Extract the list of foods from the JSON
    List<dynamic> jsonFoods = jsonData['foods'];

    // Convert the JSON data to a list of Food objects
    List<Food> foods = jsonFoods.map((json) => Food.fromJson(json)).toList();

    return foods;
  }
}
