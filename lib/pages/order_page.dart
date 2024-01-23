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
                icon: const Icon(Icons.qr_code)),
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
                  .where((order) => order.status == 1)
                  .toList()),
              builder: (context, snapshot) {
                return buildOrderTab(snapshot);
              },
            ),
            FutureBuilder<List<Order>>(
              future: CallOrderApi.postData("order").then((data) => data
                  .cast<Order>()
                  .where((order) => order.status == 4)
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
        // Handle the API response if needed
      });
    });
  }

  Widget buildOrderTab(AsyncSnapshot<List<Order>> snapshot) {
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
  }
}
