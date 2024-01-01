// import "package:flutter/material.dart";
// import "package:google_fonts/google_fonts.dart";
// import "package:studyfuel/components/custom_button.dart";
// import "package:studyfuel/components/food_tile.dart";
// import "package:studyfuel/components/partner_tile.dart";
// import "package:studyfuel/models/food.dart";
// import "package:studyfuel/models/partners.dart";
// import "package:studyfuel/pages/food_details_page.dart";
// import "package:studyfuel/pages/partner_details_page.dart";
// import "package:studyfuel/theme/colors.dart";
// import 'dart:convert';
// import 'package:flutter/services.dart';

// class MenuPage extends StatefulWidget {
//   const MenuPage({super.key});

//   @override
//   State<MenuPage> createState() => _MenuPageState();
// }

// class _MenuPageState extends State<MenuPage> {
//   //navigation
//   void navigateToFoodDetails(int index) async {
//     // Load the list of foods from JSON
//     List<Food> foods = await loadFoodsFromJson();

//     // Check if the index is valid
//     if (index >= 0 && index < foods.length) {
//       if (!context.mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => FoodDetailsPage(
//             food: foods[index],
//           ),
//         ),
//       );
//     } else {
//       print("Invalid index: $index");
//     }
//   }

//   void navigateToPartnerDetails(int index) async {
//     // Load the list of foods from JSON
//     List<Partner> partners = await loadPartnersFromJson();

//     // Check if the index is valid
//     if (index >= 0 && index < partners.length) {
//       if (!context.mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => PartnerDetailsPage(
//             partner: partners[index],
//           ),
//         ),
//       );
//     } else {
//       print("Invalid index: $index");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[300],
//       resizeToAvoidBottomInset: true,
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         backgroundColor: Colors.transparent,
//         foregroundColor: Colors.grey[900],
//         elevation: 0,
//         title: RichText(
//           text: TextSpan(
//             children: [
//               TextSpan(
//                 text: 'Study',
//                 style:
//                     GoogleFonts.bebasNeue(fontSize: 32, color: primaryColorAlt),
//               ),
//               TextSpan(
//                 text: 'Fuel',
//                 style: GoogleFonts.bebasNeue(fontSize: 32, color: primaryColor),
//               ),
//             ],
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // banner
//             Container(
//               decoration: BoxDecoration(
//                 color: primaryColor,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               margin: const EdgeInsets.symmetric(horizontal: 25),
//               padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 40),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // message
//                       Text('First Launch on StudyFuel!',
//                           style: GoogleFonts.bebasNeue(fontSize: 20)),

//                       const SizedBox(height: 20),

//                       // redeem button
//                       CustomButton(label: "More Details", onTap: () {}),
//                       // image
//                       // Image.asset('assets/launcher.png',
//                       //   height: 1,
//                       // ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             // search bar
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 25.0),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       decoration: InputDecoration(
//                         focusedBorder: OutlineInputBorder(
//                           borderSide: const BorderSide(color: Colors.grey),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderSide: const BorderSide(color: Colors.grey),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                       ),
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: () {
//                       // Add your onTap function here
//                       // This function will be executed when the icon is tapped
//                     },
//                     child: const Padding(
//                       padding: EdgeInsets.all(8.0),
//                       child: Icon(Icons.search),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             // menu list
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 25.0),
//                   child: Text("Our Partners",
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey[800],
//                         fontSize: 18,
//                       )),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 10),

//             //Partner List
//             SizedBox(
//               height: MediaQuery.of(context).orientation == Orientation.portrait ? MediaQuery.of(context).size.height * 0.3 : MediaQuery.of(context).size.height * 0.45,
//               child: FutureBuilder<List<Partner>>(
//                 future: loadPartnersFromJson(),
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.done) {
//                     List<Partner>? partners = snapshot.data;

//                     if (partners != null && partners.isNotEmpty) {
//                       return ListView.builder(
//                         padding: const EdgeInsets.only(right: 25),
//                         scrollDirection: Axis.horizontal,
//                         itemCount: partners.length,
//                         itemBuilder: (context, index) => PartnerTile(
//                           partner: partners[index],
//                           onTap: () => navigateToPartnerDetails(index),
//                         ),
//                       );
//                     } else {
//                       return const Center(child: Text('No data available.'));
//                     }
//                   } else if (snapshot.hasError) {
//                     return Center(
//                         child: Text('Error loading data: ${snapshot.error}'));
//                   } else {
//                     return const Center(child: CircularProgressIndicator());
//                   }
//                 },
//               ),
//             ),

//             const SizedBox(height: 25),

//             // menu list
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 25.0),
//                   child: Text("Popular Foods",
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey[800],
//                         fontSize: 18,
//                       )),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 10),

//             // popular food

//             FutureBuilder<List<Food>>(
//               future: loadFoodsFromJson(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.done) {
//                   List<Food>? foods = snapshot.data;

//                   if (foods != null && foods.isNotEmpty) {
//                     return SizedBox(
//                       height: 125.00 * snapshot.data!.length.toDouble(),
//                       child: ListView.builder(
//                         physics: const FixedExtentScrollPhysics(),
//                         scrollDirection: Axis.vertical,
//                         itemCount: foods.length,
//                         itemBuilder: (context, index) => FoodTile(
//                           food: foods[index],
//                           onTap: () => navigateToFoodDetails(index),
//                         ),
//                       ),
//                     );
//                   } else {
//                     return const Center(child: Text('No data available.'));
//                   }
//                 } else if (snapshot.hasError) {
//                   return Center(
//                       child: Text('Error loading data: ${snapshot.error}'));
//                 } else {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<List<Food>> loadFoodsFromJson() async {
//     // Load the JSON file
//     String jsonString = await rootBundle.loadString('assets/json/item.json');

//     // Parse the JSON
//     final jsonData = json.decode(jsonString);

//     // Extract the list of foods from the JSON
//     List<dynamic> jsonFoods = jsonData['foods'];

//     // Convert the JSON data to a list of Food objects
//     List<Food> foods = jsonFoods.map((json) => Food.fromJson(json)).toList();

//     return foods;
//   }

//   Future<List<Partner>> loadPartnersFromJson() async {
//     // Load the JSON file
//     String jsonString = await rootBundle.loadString('assets/json/partner.json');

//     // Parse the JSON
//     final jsonData = json.decode(jsonString);

//     // Extract the list of partners from the JSON
//     List<dynamic> jsonPartners = jsonData['partners'];

//     // Convert the JSON data to a list of Food objects
//     List<Partner> partners =
//         jsonPartners.map((json) => Partner.fromJson(json)).toList();

//     return partners;
//   }
// }
