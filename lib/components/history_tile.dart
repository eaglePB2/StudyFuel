import 'package:flutter/material.dart';
import 'package:studyfuel/models/history.dart';
import 'package:studyfuel/pages/order_details_page.dart';

class HistoryTile extends StatelessWidget {
  final History history;
  final void Function()? onTap;
  
  const HistoryTile({
    super.key,
    required this.history,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderDetailsPage(orderId: history.id.toString()),
        ),
      );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Display payment_id in the top-left corner
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                history.paymentCode,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ), 
            ),
            // Display quantity in the bottom-left corner
            Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                history.date,
                style: const TextStyle(fontSize: 15),
              ),
            ),
            // Display created_at in the top-right corner
            Align(
              alignment: Alignment.topRight,
              child: Text(
                'Quantity: ${history.totalQuantity}',
                style: const TextStyle(fontSize: 15),
              ),
            ),
            // Display total_price in the bottom-right corner
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                'RM${history.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
