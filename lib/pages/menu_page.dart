import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "package:google_nav_bar/google_nav_bar.dart";
import "package:provider/provider.dart";
import "package:studyfuel/components/custom_button.dart";
import "package:studyfuel/components/custom_footer.dart";
import "package:studyfuel/components/food_tile.dart";
import "package:studyfuel/models/food.dart";
import "package:studyfuel/models/shop.dart";
import "package:studyfuel/pages/food_details_page.dart";
import "package:studyfuel/theme/colors.dart";

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  //navigation
  void navigateToFoodDetails(int index) {
    // get menu from the shop
    final shop = context.read<Shop>();
    final foodMenu = shop.foodMenu;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodDetailsPage(
          food: foodMenu[index],
        ),
      ),
    );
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // banner
          Container(
              decoration: BoxDecoration(
                  color: primaryColor, borderRadius: BorderRadius.circular(20)),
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
              )),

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
                    padding:
                        EdgeInsets.all(8.0), // Adjust the padding as needed
                    child: Icon(Icons
                        .search), // You can change the icon to your desired search icon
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

          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: foodMenu.length,
              itemBuilder: (context, index) => FoodTile(
                food: foodMenu[index],
                onTap: () => navigateToFoodDetails(index),
              ),
            ),
          ),

          const SizedBox(height: 25),

          // popular food
          // Container(
          //   decoration: BoxDecoration(
          //     color: Colors.grey[100],
          //     borderRadius: BorderRadius.circular(20),
          //   ),
          //   margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
          //   padding: const EdgeInsets.all(20),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //     children: [
          //       Row(
          //         children: [
          //           //image
          //           Image.asset('assets/favors/alfa.png', height: 60),

          //           const SizedBox(width: 20),

          //           //name, price
          //           Column(
          //               crossAxisAlignment: CrossAxisAlignment.start,
          //               children: [
          //                 //name
          //                 Text(
          //                   "Alfa Dish",
          //                   style: GoogleFonts.notoSansMono(fontSize: 18),
          //                 ),
          //                 const SizedBox(height: 10),

          //                 //price
          //                 const Text('RM XX.XX'),
          //               ]),
          //         ],
          //       ),
          //       //heart
          //       Icon(
          //         Icons.favorite_outline,
          //         color: Colors.red[300],
          //         size: 28,
          //       ),
          //     ],
          //   ),
          // )
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: 0, // Set the default selected index
        onTabChange: (index) {
          print(index);
          switch (index) {
            case 2:
              Navigator.pushReplacementNamed(context, '/cartpage');
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/profilepage');
              break;
          }
        },
      ),
    );
  }
}
