import 'package:flutter/material.dart';
import 'package:merchantfuel/api/update_order_status.dart';
import 'package:merchantfuel/models/order.dart';
import 'package:merchantfuel/theme/colors.dart';

class OrderTile extends StatefulWidget {
  final Order order;
  final Function() onOrderStatusUpdated;

  const OrderTile({
    super.key,
    required this.order,
    required this.onOrderStatusUpdated,
  });

  @override
  State<OrderTile> createState() => _OrderTileState();
}

class _OrderTileState extends State<OrderTile> {
  bool isExpanded = false;

  void updateOrderStatus() async {
    // Call the API to update the order status
    await UpdateOrderStatusApi.postData('order', widget.order.id);

    // Notify the parent widget about the order status update
    widget.onOrderStatusUpdated();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Handle tap action if needed
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(bottom: 25),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.order.paymentCode,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.order.date,
                      style: const TextStyle(fontSize: 15),
                    ),

                    const SizedBox(height: 20),
                    Text(
                      "Customer Name : \n${widget.order.memberName}",
                      style: const TextStyle(fontSize: 15),
                    ),
                    Text(
                      "Customer Phone : \n${widget.order.memberPhone}",
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 20),
                    if (widget.order.status == 1)
                      ElevatedButton(
                        onPressed: () async {
                          await UpdateOrderStatusApi.postData(
                              'order', widget.order.id);
                          widget.onOrderStatusUpdated();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                        ),
                        child: const Text('Complete order'),
                      ),
                    if (widget.order.status == 5)
                      ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: unselectedLabelColor,
                        ),
                        child: const Text('Waiting to Confirm'),
                      ),
                    if (widget.order.status == 4)
                      ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: unselectedLabelColor,
                        ),
                        child: const Text('On hold'),
                      ),
                  ],
                ),
                // Right Column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    RotatedBox(
                      quarterTurns: isExpanded ? 1 : 0,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            isExpanded = !isExpanded;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 50),
                    Text(
                      'Quantity: ${widget.order.totalQuantity}',
                      style: const TextStyle(fontSize: 15),
                    ),
                    Text(
                      'RM${widget.order.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 20),
                    ),
                  ],
                ),
              ],
            ),
            // Center Column
            isExpanded
                ? Column(
                    children: [
                      const Divider(
                        color: Colors.black,
                        height: 20, // Adjust the height as needed
                        thickness: 2, // Adjust the thickness as needed
                      ),
                      SizedBox(
                        height: 60,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image on the left
                            Image.network(
                              widget.order.capsuleImage,
                              width: 50,
                              height: 50,
                            ),
                            const SizedBox(
                                width: 10), // Adjust spacing as needed
                            // Text information on the right
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Food name on the top-right
                                  Text(
                                    widget.order.productName,
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  // Price on the bottom-right
                                  Text(
                                    'RM ${widget.order.singlePrice.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Container(),
          ],
        ),
      ),
    );
  }
}
