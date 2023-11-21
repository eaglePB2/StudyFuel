import "package:firebase_auth/firebase_auth.dart";
import "package:fl_chart/fl_chart.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "package:merchantfuel/components/food_tile.dart";
import "package:merchantfuel/graphs/bar_chart.dart";
import "package:merchantfuel/graphs/pie_chart.dart";
import "package:merchantfuel/models/food.dart";
import "package:merchantfuel/pages/food_details_page.dart";
import "package:merchantfuel/theme/colors.dart";
import 'dart:convert';
import 'package:flutter/services.dart';
import "package:merchantfuel/graphs/line_chart.dart";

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
                text: 'Merchant',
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
                      Text('Welcome back, Merchant Name!',
                          style: GoogleFonts.bebasNeue(fontSize: 20)),
                      Text('Your current earnings: RM XX.XX',
                          style: GoogleFonts.bebasNeue(fontSize: 15)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 25),
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
                child: const LineChartSS(),
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 25),
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
                child: const PieChartSS(),
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 25),
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
                child: const BarChartSS(),
              ),
            ),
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
