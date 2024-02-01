import 'package:flutter/material.dart';
import 'package:studyfuel/models/order.dart';
import 'package:studyfuel/pages/order_details_page.dart';

class OrderTile extends StatelessWidget {
  final Order order;

  const OrderTile({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    int calculateETA(DateTime orderDate) {
      // Add 30 minutes to the order date to get estimated arrival time
      DateTime estimatedArrivalTime =
          orderDate.add(const Duration(minutes: 30));

      // Get the current time
      DateTime currentTime = DateTime.now();

      // Calculate time difference between estimated arrival time and current time
      Duration timeDifference = estimatedArrivalTime.difference(currentTime);

      // Extract the minutes from the time difference
      int etaMinutes = timeDifference.inMinutes;

      return etaMinutes;
    }

    String etaDateString = order.date;
    DateTime etaDate = DateTime.parse(etaDateString);
    int etaMinutes = calculateETA(etaDate);

    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                OrderDetailsPage(orderId: order.id.toString()),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: (currentBrightness == Brightness.light)
              ? Colors.grey[100]
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.paymentCode,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      Text(
                        order.date,
                        style: const TextStyle(fontSize: 15, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),
                      (order.status == 1 && etaMinutes > 0)
                          ? Text(
                              'ETC: $etaMinutes minutes',
                              style: const TextStyle(fontSize: 15, color: Colors.black),
                            )
                          : (order.status == 1)
                              ? const Text(
                                  'Refer Food Status',
                                  style: TextStyle(fontSize: 15, color: Colors.black),
                                )
                              : (order.status == 4)
                                  ? const Text(
                                      'Partially Completed',
                                      style: TextStyle(fontSize: 15, color: Colors.black),
                                    )
                                  : Container(),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Quantity: ${order.totalQuantity}',
                        style: const TextStyle(fontSize: 15, color: Colors.black),
                      ),
                      Text(
                        'RM${order.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 20, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
