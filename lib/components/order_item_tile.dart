import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // name, price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // name
                    Text(
                      order.productName.length > 20
                          ? '${order.productName.substring(0, 20)}...' // Display up to 20 characters
                          : order.productName,
                      style: GoogleFonts.notoSansMono(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    // price
                    Text('RM ${order.productPrice.toStringAsFixed(2)}'),
                  ],
                ),
              ],
            ),
            // heart
            Column(
              children: [
                const Text("Quantity"),
                Text(order.productQuantity.toString()),
                
              ],
            ),
          ],
        ),
      ),
    );
  }
}
