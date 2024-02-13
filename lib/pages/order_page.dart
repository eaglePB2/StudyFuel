import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:merchantfuel/Services/gen_qr.dart';
import 'package:merchantfuel/api/get_order.dart';
import 'package:merchantfuel/components/order_tile.dart';
import 'package:merchantfuel/models/order.dart';
import 'package:merchantfuel/theme/colors.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  List<Order> orders = [];
  List<Order> refreshedOrders = [];

  @override
  void initState() {
    super.initState();
    // Initialize the TabController with the length of tabs
    tabController = TabController(length: 3, vsync: this);
    // Start automatic updates
    startAutomaticUpdates();
  }

  @override
  void dispose() {
    // Dispose of the TabController when the widget is disposed
    tabController.dispose();
    super.dispose();
  }

  // Function to start automatic updates
  void startAutomaticUpdates() async {
    // Set up a periodic timer to refresh data every 30 seconds
    Timer.periodic(const Duration(seconds: 30), (timer) {
      print('refresh');
      refreshData();
    });
  }

  Future<void> refreshData() async {
    try {
      List<Order>? refreshedOrders =
          await CallOrderApi.postDataWithRetries("order");

      if (!listEquals(orders, refreshedOrders)) {
        // Compare the lists
        setState(() {
          orders = refreshedOrders;
        });
      }
    } catch (error) {
      // Handle errors...
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Incoming orders"),
          backgroundColor: primaryColorAlt,
          automaticallyImplyLeading: false,
          actions: [
            Row(
              children: [
                FutureBuilder<List<Order>>(
                  future: CallOrderApi.postDataWithRetries("order"),
                  builder: (context, snapshot) {
                    return Builder(
                      builder: (BuildContext innerContext) {
                        // Access the first order in the list
                        Order? firstOrder = snapshot.data?.isNotEmpty ?? false
                            ? snapshot.data![0]
                            : null;
                        // Extract the partnerId from the first order
                        int? partnerId = firstOrder?.partnerId;

                        return IconButton(
                          onPressed: () {
                            if (partnerId != null) {
                              Navigator.push(
                                innerContext,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      QrCodePage(id: partnerId),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.qr_code),
                        );
                      },
                    );
                  },
                ),
                // buildRefreshButton(), // Add the refresh button
              ],
            ),
          ],
          bottom: TabBar(
            indicatorColor: primaryColor,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: const Color.fromARGB(255, 128, 128, 128),
            controller: tabController,
            tabs: const [
              Tab(text: "Ongoing Order"),
              Tab(text: "Ready to Pick Up"),
              Tab(text: "Completed")
            ],
          ),
        ),
        body: TabBarView(
          controller: tabController,
          children: [
            buildOrderTab([1]), // First Tab: Order Status ID = 1
            buildOrderTab([4, 5]), // Second Tab: Order Status ID = 4 or 5
            buildOrderTab([6]), // Third Tab: Order Status ID = 6
          ],
        ),
      ),
    );
  }

  Widget buildOrderTab(List<int> statusIds) {
    return FutureBuilder<List<Order>>(
      future: CallOrderApi.postDataWithRetries("order").then((data) => data
          .cast<Order>()
          .where((order) => statusIds.contains(order.status))
          .toList()),
      builder: (context, snapshot) {
        return buildOrderList(snapshot);
      },
    );
  }

  Widget buildOrderList(AsyncSnapshot<List<Order>> snapshot) {
    if (snapshot.connectionState == ConnectionState.done) {
      List<Order>? orders = snapshot.data;

      if (orders != null && orders.isNotEmpty) {
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 15),
                scrollDirection: Axis.vertical,
                itemCount: orders.length,
                itemBuilder: (context, index) => OrderTile(
                  order: orders[index],
                  onOrderStatusUpdated: refreshData,
                ),
              ),
            ),
          ],
        );
      } else {
        return const Center(child: Text('No data available.'));
      }
    } else if (snapshot.hasError) {
      return Center(child: Text('Error loading data: ${snapshot.error}'));
    } else {
      return const Center(child: CircularProgressIndicator());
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
}
