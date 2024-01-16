import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:merchantfuel/api/activate_product.dart';
import 'package:merchantfuel/api/get_partner.dart';
import 'package:merchantfuel/api/delete_product.dart';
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
  String name = "";

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  Future<void> refreshData() async {
    try {
      List<Product>? refreshedProducts =
          await GetProductApi.postData('partner/show');
      Map<String, dynamic> refreshedPartnerData =
          await PartnerApi.getPartnerData('partner/show');

      setState(() {
        products = refreshedProducts ?? [];
        name = refreshedPartnerData['data']['shop_name'] ?? "";
      });
    } catch (error) {
      // Handle errors...
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: buildAppBar(),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: refreshData,
            child: buildProductList(),
          ),
        ),
      ),
    );
  }

  PreferredSize buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey[900],
        elevation: 0,
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Partner',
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
    );
  }

  Widget buildProductList() {
    if (products.isEmpty) {
      return buildEmptyProductList();
    } else {
      return buildNonEmptyProductList();
    }
  }

  Widget buildEmptyProductList() {
    return SingleChildScrollView(
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.start,
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            buildPartnerInfoContainer(),
            ContainerBuilder.buildContainer(context),
            const Center(
                child:
                    Text('You have not added any product yet. Add one now!')),
            buildRefreshButton(),
          ],
        ),
      ),
    );
  }

  Widget buildNonEmptyProductList() {
    return SingleChildScrollView(
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.start,
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            buildPartnerInfoContainer(),
            ContainerBuilder.buildContainer(context),
            ...products.map((product) => ProductListItem(
              product: product,
              onChanges: refreshData,
              products: products,
              context: context,
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPartnerInfoContainer() {
    return FutureBuilder<Map<String, dynamic>>(
      future: PartnerApi.getPartnerData('partner/show'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          String? name = snapshot.data!['data']['shop_name'];

          return Container(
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
                    Text('$name', style: GoogleFonts.bebasNeue(fontSize: 20)),
                  ],
                ),
              ],
            ),
          );
        }
      },
    );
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
}

class ProductListItem extends StatelessWidget {
  final Product product;
  final VoidCallback onChanges;
  final List<Product> products;
  final BuildContext context;

  const ProductListItem({super.key, required this.product, required this.onChanges, required this.products, required this.context});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(product.id.toString()),
      background: Container(color: Colors.red),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        // Remove the dismissed item from the list
        products.remove(product);
        onChanges(); // Trigger the callback to refresh data

        // Show snackbar using Builder widget
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product Deleted Successfully!'),
          ),
        );
      },
      child: ImageContainerBuilder.buildContainerWithImage(
        context,
        product.defaultName,
        product.defaultPrice,
        product.defaultImage,
        product.defaultTags,
        product.defaultDescription,
        product.defaultImage,
        product.defaultQuantity,
        product.id,
        product.defaultProductStatus,
        () async {
          await apiDeleteProduct(product.id, context);
          onChanges(); // Trigger the callback to refresh data
        },
        (status) async {
          await apiActivateProduct(product.id, context, status);
          onChanges(); // Trigger the callback to refresh data
        },
        products,
      ),
    );
  }

  Future<void> apiDeleteProduct(int productId, BuildContext context) async {
    try {
      var res = await DeleteProductApi.postData('products/$productId/delete');
      var body = json.decode(res);

      if (body['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product Deleted Successfully!'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete the product, ${body['message']}'),
          ),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('An error occurred while deleting the product.'),
        ),
      );
      print('Error: $error');
    }
  }

  Future<void> apiActivateProduct(int productId, BuildContext context, int status) async {
    try {
      var res = await ActivateProductApi.postData('products/$productId/updateStatus', status);
      var body = json.decode(res);

      if (body['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product Status has been changed successfully!'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to change the product status, ${body['message']}'),
          ),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('An error occurred while changing the product status.'),
        ),
      );
      print('Error: $error');
    }
  }
}
