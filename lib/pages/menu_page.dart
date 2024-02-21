import "dart:io";

import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import 'package:studyfuel/api/get_food.dart';
import 'package:studyfuel/api/get_partner.dart';
import "package:studyfuel/components/food_tile.dart";
import "package:studyfuel/components/partner_tile.dart";
import "package:studyfuel/models/food.dart";
import "package:studyfuel/models/partners.dart";
import "package:studyfuel/pages/food_details_page.dart";
import "package:studyfuel/pages/partner_details_page.dart";
import "package:studyfuel/pages/search_page.dart";
import "package:studyfuel/theme/colors.dart";
import "package:studyfuel/Services/notification.dart";

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  //init partners, foods
  List<Partner> partners = []; // Assume partners is a list of Partner
  List<Food> foods = []; // Assume foods is a list of Food

  //navigation
  void navigateToFoodDetails(int index, List<Food> foods) async {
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
      debugPrint("[menu_page.dart] | Invalid index: $index");
    }
  }

  void navigateToPartnerDetails(int index) async {
    // Load the list of foods from JSON
    List<Partner> partners = await GetPartnerApi.getPublicData("partner");

    // Check if the index is valid
    if (index >= 0 && index < partners.length) {
      if (!context.mounted) return;

      Map<String, dynamic> partnersMap = partners[index].toJson();
      print(partnersMap);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PartnerDetailsPage(
            partnerData: partnersMap,
          ),
        ),
      );
    } else {
      debugPrint("[menu_page.dart] | Invalid index: $index");
    }
  }

  Widget buildRefreshButton() {
    return GestureDetector(
      onTap: refreshData,
      child: const Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh),
            SizedBox(width: 15.0),
          ],
        ),
      ),
    );
  }

  Future<void> refreshData() async {
    List<Partner>? refreshedPartners =
        await GetPartnerApi.getPublicData("partner");

    List<Food>? refreshedFoods = await GetFoodApi.getPublicData("products");

    // Update the state with the new data
    setState(() {
      // Update your state variables
      // For example, if you have a List<Partner> and List<Food> in your state,
      // update them with the new data
      // Example:
      partners = refreshedPartners;
      foods = refreshedFoods;
    });
  }

  @override
  void initState() {
    super.initState();
    Notificate.initialize(flutterLocalNotificationsPlugin);
  }

  @override
  Widget build(BuildContext context) {
    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;

    return Theme(
      data: ThemeData(brightness: currentBrightness),
      child: Scaffold(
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
                  style: GoogleFonts.bebasNeue(
                      fontSize: 32, color: primaryColorAlt),
                ),
                TextSpan(
                  text: 'Fuel',
                  style:
                      GoogleFonts.bebasNeue(fontSize: 32, color: primaryColor),
                ),
              ],
            ),
          ),
          actions: [
            // Logout Button For Bug Test

            // IconButton(
            //   icon: const Icon(Icons.logout),
            //   onPressed: () async {
            //     try {
            //       await Notificate.showBigTextNotification(
            //         id: 1,
            //         title: "New message title",
            //         body: "Your long body",
            //         fln: flutterLocalNotificationsPlugin,
            //       );
            //     } catch (e) {
            //       print("Error showing notification: $e");
            //     }
            //   },
            // ),

            IconButton(
              icon: Icon(Icons.search,
                  color: (currentBrightness == Brightness.light)
                      ? primaryColorAlt
                      : primaryColor),
              onPressed: () async {
                List<Food>? foods = await GetFoodApi.getPublicData("products");
                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SearchPage(foodList: foods),
                  ),
                );
              },
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: refreshData,
          child: SingleChildScrollView(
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
                  padding:
                      const EdgeInsets.symmetric(vertical: 25, horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // message
                          Text('Welcome to StudyFuel!',
                              style: GoogleFonts.bebasNeue(fontSize: 20)),
                          Text('Our application is only for self-pickup only!',
                              style: GoogleFonts.bebasNeue(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // menu list
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.0),
                      child: Text("Our Partners",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          )),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                //Partner List
                SizedBox(
                  height:
                      MediaQuery.of(context).orientation == Orientation.portrait
                          ? MediaQuery.of(context).size.height * 0.3
                          : MediaQuery.of(context).size.height * 0.45,
                  child: FutureBuilder<List<Partner>>(
                    future: GetPartnerApi.getPublicData("partner"),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        List<Partner>? partners = snapshot.data;

                        if (partners != null && partners.isNotEmpty) {
                          return ListView.builder(
                            padding: const EdgeInsets.only(right: 25),
                            scrollDirection: Axis.horizontal,
                            itemCount: partners.length,
                            itemBuilder: (context, index) => PartnerTile(
                              partner: partners[index],
                              onTap: () => navigateToPartnerDetails(index),
                            ),
                          );
                        } else if (snapshot.hasError) {
                          String errorMessage = 'Error loading data';
                          if (snapshot.error is SocketException) {
                            errorMessage =
                                'Network problem. Please check your connection.';
                          } else if (snapshot.error is HttpException) {
                            errorMessage =
                                'Server problem. Please try again later.';
                          } else {
                            errorMessage =
                                'An error occurred: ${snapshot.error}';
                          }
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(errorMessage, textAlign: TextAlign.center),
                              buildRefreshButton(),
                            ],
                          );
                        } else {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'The data is empty. Press the button to refresh.',
                                textAlign: TextAlign.center,
                              ),
                              buildRefreshButton(),
                            ],
                          );
                        }
                      } else if (snapshot.hasError) {
                        return Center(
                            child:
                                Text('Error loading data: ${snapshot.error}'));
                      } else {
                        return const Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
                ),

                const SizedBox(height: 25),

                // menu list
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.0),
                      child: Text("Popular Foods",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          )),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // popular food

                FutureBuilder<List<Food>>(
                  future: GetFoodApi.getPublicData("products"),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      List<Food>? foods = snapshot.data;

                      if (foods != null && foods.isNotEmpty) {
                        foods.sort((a, b) => b.rating.compareTo(a.rating));
                        List<Food> topFoods = foods.sublist(
                            0, (foods.length > 5 ? 5 : foods.length));

                        return SizedBox(
                          height: 130.00 * topFoods.length.toDouble(),
                          child: ListView.builder(
                            physics:
                                const NeverScrollableScrollPhysics(), // Set physics to make it not scrollable
                            scrollDirection: Axis.vertical,
                            itemCount: topFoods.length,
                            itemBuilder: (context, index) => FoodTile(
                              food: topFoods[index],
                              onTap: () =>
                                  navigateToFoodDetails(index, topFoods),
                            ),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        String errorMessage = 'Error loading data';
                        if (snapshot.error is SocketException) {
                          errorMessage =
                              'Network problem. Please check your connection.';
                        } else if (snapshot.error is HttpException) {
                          errorMessage =
                              'Server problem. Please try again later.';
                        } else {
                          errorMessage = 'An error occurred: ${snapshot.error}';
                        }
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(errorMessage, textAlign: TextAlign.center),
                            buildRefreshButton(),
                          ],
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                                'All partners are currently resting. Please try again later.',
                                textAlign: TextAlign.center),
                            buildRefreshButton(),
                          ],
                        );
                      } else {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'The data is empty. Press the button to refresh.',
                              textAlign: TextAlign.center,
                            ),
                            buildRefreshButton(),
                          ],
                        );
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
        ),
      ),
    );
  }
}
