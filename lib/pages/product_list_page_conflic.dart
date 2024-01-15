// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// <<<<<<< Updated upstream
// import 'package:merchantfuel/api/delete_product.dart';
// =======
// import 'package:merchantfuel/api/get_partner.dart';
// >>>>>>> Stashed changes
// import 'package:merchantfuel/models/product.dart';
// import 'package:merchantfuel/api/get_product.dart';
// import 'package:merchantfuel/models/product_item.dart';
// import 'package:merchantfuel/theme/colors.dart';

// class ProductListPage extends StatefulWidget {
//   const ProductListPage({super.key});

//   @override
//   State<ProductListPage> createState() => _ProductListPageState();
// }

// class _ProductListPageState extends State<ProductListPage> {
//   List<Product> products = [];
//   String name = "";

//   @override
//   void initState() {
//     super.initState();
//     refreshData();
//   }

//   Future<void> refreshData() async {
//     List<Product>? refreshedProducts =
//         await GetProductApi.postData('partner/show');
//     Map<String, dynamic> refreshedPartnerData =
//         await PartnerApi.getPartnerData('partner/show');

//     setState(() {
//       products = refreshedProducts;
// <<<<<<< Updated upstream
//       print(products);
// =======
//       name = refreshedPartnerData['data']['shop_name'];
// >>>>>>> Stashed changes
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: Scaffold(
//         resizeToAvoidBottomInset: true,
//         appBar: AppBar(
//           automaticallyImplyLeading: false,
//           backgroundColor: Colors.transparent,
//           foregroundColor: Colors.grey[900],
//           elevation: 0,
//           title: RichText(
//             text: TextSpan(
//               children: [
//                 TextSpan(
//                   text: 'Merchant',
//                   style: GoogleFonts.bebasNeue(
//                     fontSize: 32,
//                     color: primaryColorAlt,
//                   ),
//                 ),
//                 TextSpan(
//                   text: 'Fuel',
//                   style: GoogleFonts.bebasNeue(
//                     fontSize: 32,
//                     color: primaryColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         body: SafeArea(
//           child: RefreshIndicator(
//             onRefresh: refreshData,
// <<<<<<< Updated upstream
//             child: Stack(
//               children: <Widget>[
//                 ListView(),
//                 FutureBuilder<List<Product>>(
//                   future: GetProductApi.postData('partner/show'),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return const Center(child: CircularProgressIndicator());
//                     } else if (snapshot.hasError) {
//                       return Center(child: Text('Error: ${snapshot.error}'));
//                     } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                       return SingleChildScrollView(
//                         child: Center(
//                           child: Wrap(
//                             alignment: WrapAlignment.start,
//                             spacing: 8.0,
//                             runSpacing: 8.0,
//                             children: [
//                               ContainerBuilder.buildContainer(
//                                   context), // Default container
//                               const Center(
//                                   child: Text(
//                                       'You have not added any product yet. Add one now!')),
//                               GestureDetector(
//                                 onTap: () {
//                                   refreshData(); // Call your refresh function
//                                 },
//                                 child: const Center(
//                                   child: Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       Icon(Icons.refresh),
//                                       SizedBox(width: 15.0),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     } else {
//                       List<Product>? products = snapshot.data;
//                       // Build the UI with the actual product data and default container
//                       return SingleChildScrollView(
//                         child: Center(
//                           child: Wrap(
//                             alignment: WrapAlignment.start,
//                             spacing: 8.0,
//                             runSpacing: 8.0,
//                             children: [
//                               ContainerBuilder.buildContainer(
//                                   context), // Default container
//                               ...products!.map((product) {
//                                 return ImageContainerBuilder
//                                     .buildContainerWithImage(
//                                   context,
//                                   product.defaultName,
//                                   product.defaultPrice,
//                                   product.defaultImage,
//                                   product.defaultTags,
//                                   product.defaultDescription,
//                                   product.defaultImage,
//                                   product.defaultQuantity,
//                                   product.id,
//                                   () async {
//                                     await apiDeleteProduct(product
//                                         .id); // Call the API to delete the product
//                                     refreshData(); // Refresh the data after deletion
//                                   },
//                                   products,
//                                 );
//                               }),
//                             ],
//                           ),
//                         ),
//                       );
//                     }
//                   },
//                 ),
//               ],
//             ),
// =======
//             child: buildProductList(),
// >>>>>>> Stashed changes
//           ),
//         ),
//       ),
//     );
//   }

// <<<<<<< Updated upstream
//   Future<void> apiDeleteProduct(int productId) async {
//     var res = await DeleteProductApi.postData('products/$productId/delete');
//     var body = json.decode(res);
//     if (body['success']) {
//       // Display success Snackbar
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Food Deleted Successfully!'),
//         ),
//       );
//       // Implement your logic to make an API call to delete the product
//       // This is just a placeholder, replace it with your actual API call logic
//       // await YourApiService.deleteProduct(productId);
//       print('Product with ID $productId deleted.');
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Failed to delete the food, error code is: '),
//         ),
//       );
//     }
//   }
// =======
//   Widget buildAppBar() {
//     return AppBar(
//       automaticallyImplyLeading: false,
//       backgroundColor: Colors.transparent,
//       foregroundColor: Colors.grey[900],
//       elevation: 0,
//       title: RichText(
//         text: TextSpan(
//           children: [
//             TextSpan(
//               text: 'Partner',
//               style: GoogleFonts.bebasNeue(
//                 fontSize: 32,
//                 color: primaryColorAlt,
//               ),
//             ),
//             TextSpan(
//               text: 'Fuel',
//               style: GoogleFonts.bebasNeue(
//                 fontSize: 32,
//                 color: primaryColor,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget buildProductList() {
//     if (products.isEmpty) {
//       return buildEmptyProductList();
//     } else {
//       return buildNonEmptyProductList();
//     }
//   }

//   Widget buildEmptyProductList() {
//     return SingleChildScrollView(
//       child: Center(
//         child: Wrap(
//           alignment: WrapAlignment.start,
//           spacing: 8.0,
//           runSpacing: 8.0,
//           children: [
//             buildPartnerInfoContainer(),
//             ContainerBuilder.buildContainer(context),
//             const Center(
//                 child:
//                     Text('You have not added any product yet. Add one now!')),
//             buildRefreshButton(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget buildNonEmptyProductList() {
//     return SingleChildScrollView(
//       child: Center(
//         child: Wrap(
//           alignment: WrapAlignment.start,
//           spacing: 8.0,
//           runSpacing: 8.0,
//           children: [
//             buildPartnerInfoContainer(),
//             ContainerBuilder.buildContainer(context),
//             ...products.map((product) => ProductListItem(product)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget buildPartnerInfoContainer() {
//     return FutureBuilder<Map<String, dynamic>>(
//       future: PartnerApi.getPartnerData('partner/show'),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         } else if (snapshot.hasError) {
//           return Center(child: Text('Error: ${snapshot.error}'));
//         } else {
//           String? name = snapshot.data!['data']['shop_name'];

//           return Container(
//             decoration: BoxDecoration(
//               color: primaryColor,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             margin: const EdgeInsets.symmetric(horizontal: 25),
//             padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 40),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('$name', style: GoogleFonts.bebasNeue(fontSize: 20)),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         }
//       },
//     );
//   }

//   Widget buildRefreshButton() {
//     return GestureDetector(
//       onTap: refreshData,
//       child: const Center(
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.refresh),
//             SizedBox(width: 15.0),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class ProductListItem extends StatelessWidget {
//   final Product product;

//   const ProductListItem(this.product, {super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ImageContainerBuilder.buildContainerWithImage(
//       context,
//       product.defaultName,
//       product.defaultPrice,
//       product.defaultImage,
//       product.defaultTags,
//       product.defaultDescription,
//       product.defaultImage,
//       product.defaultQuantity,
//       product.id,
//     );
//   }
// >>>>>>> Stashed changes
// }
