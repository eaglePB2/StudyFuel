import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:studyfuel/components/food_tile.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/models/partners.dart';
import 'package:studyfuel/pages/food_details_page.dart';
import 'package:studyfuel/theme/colors.dart';

class PartnerDetailsPage extends StatefulWidget {
  final Partner partner;
  const PartnerDetailsPage({super.key, required this.partner});

  @override
  State<PartnerDetailsPage> createState() => _PartnerDetailsPageState();
}

class _PartnerDetailsPageState extends State<PartnerDetailsPage> {
  late Partner partner;

  @override
  void initState() {
    super.initState();
    partner = widget.partner;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.grey[900],
        ),
        body: SingleChildScrollView(
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Rating
                    Column(
                      children: [
                        Text(partner.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                        Icon(
                          Icons.star,
                          color: Colors.yellow[800],
                          size: 28,
                        ),
                      ],
                    ),
        
                    // Merchant Image
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Container(
                        height: MediaQuery.of(context).orientation == Orientation.portrait ? MediaQuery.of(context).size.height * 0.2 : MediaQuery.of(context).size.height * 0.3,
                        width: MediaQuery.of(context).orientation == Orientation.portrait ? MediaQuery.of(context).size.height * 0.2 : MediaQuery.of(context).size.height * 0.3,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle, 
                          color: Colors.grey[300],
                          image: DecorationImage(image: AssetImage(partner.headerImage), fit: BoxFit.cover,)
                        ),
                        
                      ),
                      
                    ),
        
                    // ???
                    Column(
                      children: [
                        const Text("???", style: TextStyle(fontWeight: FontWeight.bold)),
                        Icon(
                          Icons.monitor_heart,
                          color: Colors.yellow[800],
                          size: 28,
                        ),
                      ],
                    ),
                  ],
                ),
        
                const SizedBox(height: 20),
        
                //Shop Name
                Text(partner.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                
                const SizedBox(height: 5),
                
                //Shop Desc
                Text(partner.description),
        
                const SizedBox(height: 20),
        
                //Contact
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(children: [
                    //contact button
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(8)),
                        child: const Center(
                          child: Text("Button"),
                        ),
                      ),
                    ),
                
                    const SizedBox(width: 10),
                
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(color: primaryColorAlt, borderRadius: BorderRadius.circular(8)),
                        child: const Center(
                          child: Text("Contact", style: TextStyle(color: Colors.white),),
                        ),
                      ),
                    ),
                  ],),
                ),
        
                const SizedBox(height: 10),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal:25.0),
                  child: Divider(
                    thickness: 2,
                  ),
                ),
                const SizedBox(height: 10),
        
                // food list
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0),
                    child: Text("Featured Foods",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                          fontSize: 18,
                        )),
                  ),
                ],
              ),
        
              const SizedBox(height: 10),
        
              // popular food
        
              FutureBuilder<List<Food>>(
                future: loadFoodsFromJson(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    List<Food>? foods = snapshot.data;
        
                    if (foods != null && foods.isNotEmpty) {
                      return SizedBox(
                        height: 125.00 * snapshot.data!.length.toDouble(),
                        child: ListView.builder(
                          physics: const FixedExtentScrollPhysics(),
                          scrollDirection: Axis.vertical,
                          itemCount: foods.length,
                          itemBuilder: (context, index) => FoodTile(
                            food: foods[index],
                            onTap: () => navigateToFoodDetails(index),
                          ),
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
              ],
            ),
          ),
        ));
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

  //navigation
  void navigateToFoodDetails(int index) async {
    // Load the list of foods from JSON
    List<Food> foods = await loadFoodsFromJson();

    // Check if the index is valid
    if (index >= 0 && index < foods.length) {
      if (!context.mounted) return;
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
}
