import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "package:studyfuel/components/custom_button.dart";
import "package:studyfuel/components/food_tile.dart";
import "package:studyfuel/models/food.dart";
import "package:studyfuel/pages/food_details_page.dart";
import "package:studyfuel/theme/colors.dart";

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  //init food menu
  List foodMenu = [
    //alpha food
    Food(
        name: "Alpha",
        price: "7.80",
        imagePath: "assets/products/alpha.png",
        rating: "4.5",
        description: "lorem ipsum"
        ),

    //beta food
    Food(
        name: "Beta",
        price: "8.00",
        imagePath: "assets/products/beta.png",
        rating: "4.33",
        description: "lorem ipsum2"
        ),
    
    //gamma food 
    Food(
        name: "Gamma",
        price: "7.20",
        imagePath: "assets/products/beta.png",
        rating: "4.00",
        description: "lorem ipsum3"
        ),
  ];

  //navigation
  void navigateToFoodDetails(int index){
    Navigator.push(context, MaterialPageRoute(builder: (context) => FoodDetailsPage(
      food: foodMenu[index],

    ),
    ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey[300],
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Icon(color: Colors.grey[900], Icons.menu),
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
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // banner
            Container(
                decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(20)),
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

            const SizedBox(height: 20),

            // menu list
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Text("Food Menu",
                  style: TextStyle( 
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                    fontSize: 18,
                  )),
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
        )
      );
  }
}
