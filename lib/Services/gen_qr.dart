import 'package:flutter/material.dart';
import 'package:merchantfuel/api/get_qr.dart';
import 'package:merchantfuel/theme/colors.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrCodePage extends StatefulWidget {
  final int id;
  const QrCodePage({
    super.key,
    required this.id,
    });

  @override
  _QrCodePageState createState() => _QrCodePageState();
}

class _QrCodePageState extends State<QrCodePage> {
  late Future<Map<String, dynamic>> qrCodeData;

  @override
  void initState() {
    super.initState();
    qrCodeData = GetQR.getDataWithRetries('partner', widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Page'),
        backgroundColor: primaryColorAlt,
      ),
      body: Center(
        child: FutureBuilder<Map<String, dynamic>>(
          future: qrCodeData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              } else {
                return buildQrCodeContent(snapshot.data!);
              }
            } else {
              return const CircularProgressIndicator();
            }
          },
        ),
      ),
    );
  }

  Widget buildQrCodeContent(Map<String, dynamic> dataForQRCode) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Display the QR code
        QrImageView(
          data: dataForQRCode["random_code"]!,
          version: QrVersions.auto,
          size: 200.0,
        ),
        const SizedBox(height: 20),
        // Display the QR code content as text
        Text(
          dataForQRCode["shop_name"]!,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
