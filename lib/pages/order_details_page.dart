import 'package:flutter/material.dart';
import 'package:studyfuel/api/get_order_detail.dart';
import 'package:studyfuel/components/order_item_tile.dart';
import 'package:studyfuel/models/order_item.dart';
import 'package:studyfuel/theme/colors.dart';

class OrderDetailsPage extends StatelessWidget {
  final String orderId;
  const OrderDetailsPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    // Implement your OrderDetailsPage UI using the orderId
    return Scaffold(
      appBar: AppBar(
        title: const Text("My orders"),
        backgroundColor: primaryColorAlt,
      ),
      body: FutureBuilder<List<OrderItem>>(
        future: CallOrderItemsApi.postData("order", int.parse(orderId))
            .then((dynamic data) => data.cast<OrderItem>().toList()),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            List<OrderItem>? orderItems = snapshot.data;
            if (orderItems != null && orderItems.isNotEmpty) {
              return ListView.builder(
                padding: const EdgeInsets.only(top: 15),
                scrollDirection: Axis.vertical,
                itemCount: orderItems.length, 
                //itemBuilder: (context, index) => const Placeholder()
                itemBuilder: (context, index) => OrderTile(
                  order: orderItems[index],
                  onTap: () {},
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
      ),
    );
  }
}
