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

  @override
  void initState() {
    super.initState();
    // Initialize the TabController with the length of tabs
    tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    // Dispose of the TabController when the widget is disposed
    tabController.dispose();
    super.dispose();
  }

  Future<void> refreshData() async {
    try {
      List<Order>? refreshedOrders =
          await CallOrderApi.postDataWithRetries("order");

      setState(() {
        orders = refreshedOrders ?? [];
      });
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
            FutureBuilder<List<Order>>(
              future: CallOrderApi.postDataWithRetries("order"),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    // Access the first order in the list
                    Order firstOrder = snapshot.data![0];

                    // Extract the partnerId from the first order
                    int? partnerId = firstOrder.partnerId;

                    if (partnerId != null) {
                      return IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QrCodePage(id: partnerId),
                            ),
                          );
                        },
                        icon: const Icon(Icons.qr_code),
                      );
                    } else {
                      // Handle the case when partnerId is null
                      return const Text('Partner ID not found');
                    }
                  } else {
                    return const SizedBox(); // Return an empty widget or handle the case when there is no data
                  }
                } else {
                  return const CircularProgressIndicator();
                }
              },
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
            // First Tab: Order Status ID = 1
            FutureBuilder<List<Order>>(
              future: CallOrderApi.postDataWithRetries("order").then((data) =>
                  data
                      .cast<Order>()
                      .where((order) => order.status == 1)
                      .toList()),
              builder: (context, snapshot) {
                return buildOrderTab(snapshot);
              },
            ),

            // Second Tab: Order Status ID = 4
            FutureBuilder<List<Order>>(
              future: CallOrderApi.postDataWithRetries("order").then((data) =>
                  data
                      .cast<Order>()
                      .where((order) => order.status == 4 || order.status == 5)
                      .toList()),
              builder: (context, snapshot) {
                return buildOrderTab(snapshot);
              },
            ),

            // Third Tab: Order Status ID = 6
            FutureBuilder<List<Order>>(
              future: CallOrderApi.postDataWithRetries("order").then((data) =>
                  data
                      .cast<Order>()
                      .where((order) => order.status == 6)
                      .toList()),
              builder: (context, snapshot) {
                return buildOrderTab(snapshot);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOrderTab(AsyncSnapshot<List<Order>> snapshot) {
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
}
