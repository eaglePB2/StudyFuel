import 'package:flutter/material.dart';
import 'package:studyfuel/pages/order_page.dart';
import 'package:studyfuel/pages/history_page.dart';
import 'package:studyfuel/pages/result_page.dart';
import 'package:studyfuel/theme/colors.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage>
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
              icon: const Icon(Icons.qr_code)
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
          children: const [
            // Content of the "Current" tab
            OrderPage(),
            // Content of the "History" tab
            HistoryPage(),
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
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultPage(data: scanData.code!),
        ),
      );
    });
  }
}
