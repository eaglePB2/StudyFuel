import 'dart:async';

import 'package:flutter/material.dart';
import 'package:studyfuel/api/get_order.dart';
import 'package:studyfuel/api/post_order_status.dart';
import 'package:studyfuel/models/order.dart';
import "package:studyfuel/components/order_tile.dart";
import 'package:studyfuel/theme/colors.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<OrderPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  late QRViewController controller;
  Barcode? result;

  @override
  void initState() {
    super.initState();
    // Initialize the TabController with the length of tabs
    tabController = TabController(length: 2, vsync: this);
    // Start automatic updates
    startAutomaticUpdates();
  }

  // Function to start automatic updates
  void startAutomaticUpdates() async {
    // Set up a periodic timer to refresh data every 30 seconds
    Timer.periodic(const Duration(seconds: 30), (timer) {
      print('refresh');
      reloadPage();
    });
  }

  @override
  void dispose() {
    // Dispose of the TabController when the widget is disposed
    tabController.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("My orders"),
          backgroundColor: primaryColorAlt,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: () => openQRScanner(context),
              icon: const Icon(Icons.qr_code_scanner),
            ),
            IconButton(
              onPressed: () => reloadPage(),
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            indicatorColor: primaryColor,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: unselectedLabelColor,
            controller: tabController,
            tabs: const [Tab(text: "current"), Tab(text: "history")],
          ),
        ),
        body: TabBarView(
          controller: tabController,
          children: [
            FutureBuilder<List<Order>>(
              future: CallOrderApi.postData("order").then((data) => data
                  .cast<Order>()
                  .where((order) => order.status < 6)
                  .toList()),
              builder: (context, snapshot) {
                return buildOrderTab(snapshot);
              },
            ),
            FutureBuilder<List<Order>>(
              future: CallOrderApi.postData("order").then((data) => data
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

  Future<void> openQRScanner(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SizedBox(
          height: 400,
          child: QRView(
            key: qrKey,
            onQRViewCreated: onQRViewCreated,
          ),
        );
      },
    );
  }

  void onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      controller.pauseCamera();
      setState(() {
        result = scanData;
      });
      // Create an instance of PostOrderStatusApi
      PostOrderStatusApi postOrderStatusApi = PostOrderStatusApi();

      // Call the non-static postData method
      postOrderStatusApi
          .postData("order/qrorder/update", scanData.code!)
          .then((response) {
        if (response.statusCode == 200) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("Scan Successful"),
                content: const Text("Your received food has been updated!"),
                actions: <Widget>[
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () {
                      Navigator.of(context).pop();
                      controller.stopCamera();
                      Navigator.of(context).pop();
                      reloadPage();
                    },
                  ),
                ],
              );
            },
          );
        } else {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("Error"),
                content: const Text(
                    "The scan result is failed, please try scan again."),
                actions: <Widget>[
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () {
                      Navigator.of(context).pop();
                      controller.stopCamera();
                      reloadPage();
                    },
                  ),
                ],
              );
            },
          );
        }
      });
    });
  }

  Widget buildOrderTab(AsyncSnapshot<List<Order>> snapshot) {
    if (snapshot.connectionState == ConnectionState.done) {
      List<Order>? orders = snapshot.data;
      if (orders != null && orders.isNotEmpty) {
        return ListView.builder(
          padding: const EdgeInsets.only(top: 15),
          scrollDirection: Axis.vertical,
          itemCount: orders.length,
          itemBuilder: (context, index) => OrderTile(
            //orderID: orders,
            order: orders[index],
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
  }

  void reloadPage() {
    setState(() {
      // Reset the result to null
      result = null;
    });
    // You may want to re-fetch data here if necessary
  }
}
