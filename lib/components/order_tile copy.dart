import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/models/order_item.dart';

class OrderTile extends StatelessWidget {
  final Order order;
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
        child: Column(
          children: [
            for (var orderItem in order.orderItems)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    // image
                    Image.asset(order.imagePath, height: 60),
                    const SizedBox(width: 20),
                    // name, price
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          orderItem.productName.length > 20
                              ? '${orderItem.productName.substring(0, 20)}...' // Display up to 20 characters
                              : order.name,
                          style: GoogleFonts.notoSansMono(fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 10),
                        // price
                        Text('Quantity: ${orderItem.productQuantity}'),
                      ],
                    ),
                  ],
                ),
                // heart
                Column(
                  children: [
                    const Text("Time Holder"),
                    Icon(
                      Icons.star,
                      color: Colors.yellow[800],
                      size: 28,
                    ),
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
