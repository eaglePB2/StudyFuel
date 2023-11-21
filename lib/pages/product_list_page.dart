import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import "package:merchantfuel/models/product_item.dart";
import 'package:merchantfuel/theme/colors.dart';

void main() {
  runApp(const ProductListPage());
}

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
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
        body: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  bool hasData =
                      true; // Your condition to check if data is available
                  bool isWideScreen = constraints.maxWidth > 400;

                  Widget defaultContainer = ContainerBuilder.buildContainer(context);
                  Widget customContainer1 =
                      ImageContainerBuilder.buildContainerWithImage(
                          context,
                          "Food Name 1",
                          7.80,
                          "assets/products/alpha.png");
                  Widget customContainer2 =
                      ImageContainerBuilder.buildContainerWithImage(
                          context, "Food Name 2", 8.50, "assets/products/beta.png");
                  Widget customContainer3 =
                      ImageContainerBuilder.buildContainerWithImage(
                          context, "Food Name 3",
                          8.00,
                          "assets/products/gamma.png");

                  return Wrap(
                    alignment: WrapAlignment.start,
                    spacing: 8.0, // Adjust the spacing between containers
                    runSpacing: 8.0, // Adjust the spacing between rows
                    children: [
                      defaultContainer,
                      customContainer1,
                      customContainer2,
                      customContainer3
                      // Add more custom containers as needed
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  } 
}
