import "package:flutter/material.dart";
import "package:studyfuel/api/get_order.dart";
import "package:studyfuel/components/order_tile.dart";
import 'package:studyfuel/models/order.dart';
import "package:studyfuel/pages/food_details_page.dart";

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  //navigation
  void navigateToOrderDetails(int index) async {
    /*
    // Load the list of orders from JSON
    List<dynamic> orders = await CallHistoryApi.postData("order");

    // Check if the index is valid
    if (index >= 0 && index < orders.length) {
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FoodDetailsPage(
            food: orders[index],
          ),
        ),
      );
    } else {
      print("Invalid index: $index");
    }
    */
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Order>>(
      future: CallOrderApi.postData("order")
          .then((dynamic data) => data.cast<Order>().toList()),
      builder: (context, snapshot) {
        debugPrint("ding");
        if (snapshot.connectionState == ConnectionState.done) {
          List<Order>? orders = snapshot.data;

          if (orders != null && orders.isNotEmpty) {
            return Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 15),
                scrollDirection: Axis.vertical,
                itemCount: orders.length,
                itemBuilder: (context, index) => OrderTile(
                  order: orders[index],
                  onTap: () => navigateToOrderDetails(index),
                ),
              ),
            );
          } else {
            return const Center(child: Text('No data available.'));
          }
        } else if (snapshot.hasError) {
          return Center(child: Text('Error loading data: ${snapshot.error}'));
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
