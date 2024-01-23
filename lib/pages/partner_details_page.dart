import 'package:studyfuel/api/get_food.dart';
import 'package:flutter/material.dart';
import 'package:studyfuel/components/food_tile.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/pages/food_details_page.dart';
import 'package:studyfuel/theme/colors.dart';

class PartnerDetailsPage extends StatefulWidget {
  final Map<String, dynamic> partnerData;
  const PartnerDetailsPage({super.key, required this.partnerData});

  @override
  State<PartnerDetailsPage> createState() => _PartnerDetailsPageState();
}

class _PartnerDetailsPageState extends State<PartnerDetailsPage> {
  late Map<String, dynamic> partner;

  @override
  void initState() {
    super.initState();
    partner = widget.partnerData;
  }

  // Function to generate symbols for each day
  List<String> getActiveDays() {
    const List<String> dayNames = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun'
    ];
    List<String> activeDays = [];

    List<int> apiDays = partner['days'][0].values.toList().sublist(2).cast<int>();

    for (int i = 0; i < apiDays.length; i++) {
      if (apiDays[i] == 1) {
        activeDays.add(dayNames[i]);
      }
    }

    return activeDays;
  }

  @override
  Widget build(BuildContext context) {
    print(partner);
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
                    // Merchant Image
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Container(
                        height: MediaQuery.of(context).orientation ==
                                Orientation.portrait
                            ? MediaQuery.of(context).size.height * 0.2
                            : MediaQuery.of(context).size.height * 0.3,
                        width: MediaQuery.of(context).orientation ==
                                Orientation.portrait
                            ? MediaQuery.of(context).size.height * 0.2
                            : MediaQuery.of(context).size.height * 0.3,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[300],
                            image: DecorationImage(
                              image: NetworkImage(partner['headerImage']),
                              fit: BoxFit.cover,
                            )),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                Text(partner['name'],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),

                const SizedBox(height: 5),

                //Shop Desc
                Text(
                  partner['tags'],
                  style: const TextStyle(fontWeight: FontWeight.normal),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                //Shop Operating and Rest Time
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.timer_outlined),
                        Text(
                          "${partner['businesshour'][0]['start_time'].substring(0, 5)} ~ ${partner['businesshour'][0]['end_time'].substring(0, 5)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 30,
                      child: VerticalDivider(width: 20, thickness: 2),
                    ),
                    Column(
                      children: [
                        const Icon(Icons.timer_off_outlined, color: Colors.red),
                        Text(
                          "${partner['resthour'][0]['start_time'].substring(0, 5)} ~ ${partner['resthour'][0]['end_time'].substring(0, 5)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                 Column(
                      children: [
                        const Text("Business Days:", style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(getActiveDays().join(', ')),
                      ],
                    ),

                const SizedBox(height: 20),

                //Contact
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      //Live Chat button
                      // Expanded(
                      //   child: Container(
                      //     padding: const EdgeInsets.all(15),
                      //     decoration: BoxDecoration(
                      //         color: unselectedLabelColor,
                      //         borderRadius: BorderRadius.circular(8)),
                      //     child: const Center(
                      //       child: Text("Live Chat \n(Coming Soon!)"),
                      //     ),
                      //   ),
                      // ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            showContactInfoDialog(context, partner);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                  colors: [
                                    const Color(0xFF1B59AD),
                                    primaryColorAlt
                                  ],
                                  tileMode: TileMode.repeated,
                                ),
                                borderRadius: BorderRadius.circular(8)),
                            child: const Center(
                              child: Text(
                                "Contact",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 25.0),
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
                  future: GetFoodApi.getPublicData("products"),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      List<Food>? foods = snapshot.data;
                      if (foods != null && foods.isNotEmpty) {
                        List<Food> partnerFoods = foods
                            .where((food) => food.partnerId == partner['id'])
                            .toList();
                        if (partnerFoods.isNotEmpty) {
                          return SizedBox(
                            height: 125.00 * partnerFoods.length.toDouble(),
                            child: ListView.builder(
                              physics: const FixedExtentScrollPhysics(),
                              scrollDirection: Axis.vertical,
                              itemCount: foods.length,
                              itemBuilder: (context, index) => FoodTile(
                                food: partnerFoods[index],
                                onTap: () =>
                                    navigateToFoodDetails(index, partnerFoods),
                              ),
                            ),
                          );
                        } else {
                          return const Center(
                              child: Text(
                                  'This Partner doesn\'t sold any food/beverages yet.'));
                        }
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

  //show contact
  void showContactInfoDialog(
      BuildContext context, Map<String, dynamic> partner) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(partner['name']),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Email: ${partner['shopEmail']}'),
              Text('Owner: ${partner['owner']}'),
              Text(
                  'Location: ${partner['location'] == 'NULL' ? 'Not specified' : partner['location'] ?? 'Not specified'}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  //navigation
  void navigateToFoodDetails(int index, List<Food> partnerFoods) async {
    // Check if the index is valid
    if (index >= 0 && index < partnerFoods.length) {
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FoodDetailsPage(
            food: partnerFoods[index],
          ),
        ),
      );
    } else {
      debugPrint("[partner_details_page.dart] | Invalid index: $index");
    }
  }
}
