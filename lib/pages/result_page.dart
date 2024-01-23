import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  final String data;

  const ResultPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Result'),
      ),
      body: Center(
        child: Text(
          'Captured QR Code Value: $data',
          style: const TextStyle(fontSize: 20.0), 
        ),
      ),
    );
  }
}
