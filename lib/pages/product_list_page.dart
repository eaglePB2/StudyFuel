import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:merchantfuel/models/product.dart';
import 'package:merchantfuel/api/get_product.dart';
import 'package:merchantfuel/models/product_item.dart';
import 'package:merchantfuel/theme/colors.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<Product> products = [];

  Future<void> refreshData() async {
    List<Product>? refreshedProducts =
        await GetProductApi.postData('partner/show');

    setState(() {
      products = refreshedProducts;
    });
  }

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
                    fontSize: 32,
                    color: primaryColorAlt,
                  ),
                ),
                TextSpan(
                  text: 'Fuel',
                  style: GoogleFonts.bebasNeue(
                    fontSize: 32,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: refreshData,
            child: Stack(
              children: <Widget>[
                ListView(),
                FutureBuilder<List<Product>>(
                  future: GetProductApi.postData('partner/show'),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return SingleChildScrollView(
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.start,
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              ContainerBuilder.buildContainer(
                                  context), // Default container
                              const Center(
                                  child: Text(
                                      'You have not added any product yet. Add one now!')),
                              GestureDetector(
                                onTap: () {
                                  refreshData(); // Call your refresh function
                                },
                                child: const Center(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.refresh),
                                      SizedBox(width: 15.0),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    } else {
                      List<Product>? products = snapshot.data;
                      // Build the UI with the actual product data and default container
                      return SingleChildScrollView(
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.start,
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              ContainerBuilder.buildContainer(
                                  context), // Default container
                              ...products!.map((product) {
                                return ImageContainerBuilder
                                    .buildContainerWithImage(
                                  context,
                                  product.defaultName,
                                  product.defaultPrice,
                                  product.defaultImage,
                                  product.defaultTags,
                                  product.defaultDescription,
                                  product.defaultImage,
                                  product.defaultQuantity,
                                  product.id,
                                );
                              }),
                            ],
                          ),
                        ),
                      );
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
