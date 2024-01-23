import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/api/get_status_name.dart';
import 'package:studyfuel/theme/colors.dart';

class OrderTile extends StatelessWidget {
  final order;
  final void Function()? onTap;
  const OrderTile({
    super.key,
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Future<String> getStatusName(int statusId) async {
      // Replace this with your actual API result
      Map<int, String> statusMap = await GetStatusApi.getData();
      return statusMap[statusId] ?? "Unknown Status";
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Capsule Image?
            Row(
              children: [
                const Icon(Icons.tag),
                const SizedBox(width: 5),

                // Status & Price
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FutureBuilder<String>(
                        future: getStatusName(order.productStatus),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Text("Loading..."); // Or a loading indicator
                          } else if (snapshot.hasError) {
                            return Text("Error: ${snapshot.error}");
                          } else {
                            return Text(
                              snapshot.data ?? "Unknown Status",
                              style: TextStyle(color: primaryColorAlt),
                            );
                          }
                        },
                      ),
                      Text(
                        order.productName.length > 20
                            ? '${order.productName.substring(0, 20)}...' // Display up to 20 characters
                            : order.productName,
                        style: GoogleFonts.notoSansMono(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Quantity and Price
            Row(
              children: [
                const Icon(Icons.countertops),
                const SizedBox(width: 5),
                // Quantity
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Quantity",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    Text(order.productQuantity.toString()),
                  ],
                ),
                const SizedBox(width: 100),
                const Icon(Icons.price_change),
                const SizedBox(width: 5),

                // Price
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Price",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    Text("RM ${order.productPrice.toStringAsFixed(2)}"),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
