import 'package:flutter/material.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/payment/paypal.dart';
import 'package:studyfuel/theme/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  var isExpanded = [false, false, false];

  late TimeOfDay selectedTime;

  @override
  void initState() {
    super.initState();
    selectedTime = TimeOfDay.now();
  }

  Future<void> _selectTime(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime minTime = now.add(const Duration(minutes: 30));

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null && picked != selectedTime) {
      final DateTime selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );

      if (selectedDateTime.isAfter(minTime)) {
        setState(() {
          selectedTime = picked;
        });
      } else {
        // Show an error or handle the constraint violation as needed
        if (!context.mounted) return;
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("Invalid Time"),
                content: const Text(
                    "Please select a time at least 30 minutes from now."),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text("OK"),
                  ),
                ],
              );
            });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final List<CartItem> cart = args['cart'];
    final double total = double.parse(args['grand_total']);
    return Scaffold(
        backgroundColor: Colors.grey[300],
        appBar: AppBar(
            title: const Text("Checkout"), backgroundColor: primaryColorAlt),
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              const SizedBox(height: 10),
              const Text(
                "Summary",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.black, // Color of the border
                          width: 1.0, // Width of the border
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Total Price",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "RM ${total.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.black,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: GestureDetector(
                        onTap: () {
                          _selectTime(context);
                        },
                        child: Column(
                          children: [
                            const Text(
                              "Select Time",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              selectedTime.format(context),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Text(
                "Payment Method",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 10),

              InkWell(
                onTap: () {
                  setState(() {
                    isExpanded[0] = !isExpanded[0];
                  });
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.black, // Color of the border
                      width: 1.0, // Width of the border
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(FontAwesomeIcons.paypal,
                            color: Colors.black),
                        title: const Text("Paypal"),
                        trailing: RotatedBox(
                          quarterTurns: isExpanded[0] ? 1 : 0,
                          child: const IconButton(
                            icon: Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black,
                            ),
                            onPressed: null,
                          ),
                        ),
                      ),
                      if (isExpanded[0]) // Additional content when expanded
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              Text(
                                "Press The logo below to pay with Paypal.",
                                style: TextStyle(color: Colors.grey[800]),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () async {
                                  await PaypalPayment.startPaypalCheckout(
                                      context, total, cart);
                                  if (context.mounted) {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: const Text('Payment Successful'),
                                          content: const Text(
                                              'Thank you for your purchase!'),
                                          actions: <Widget>[
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .pop(); // Close the alert
                                                Navigator.pushNamed(
                                                    context, '/activitypage');
                                                cart.clear();
                                              },
                                              child: const Text('OK'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  }
                                },
                                child: Image.asset("assets/payments/paypal.png",
                                  width: MediaQuery.of(context).size.width * (MediaQuery.of(context).orientation == Orientation.portrait ? 0.3 : 0.2),
                                  height: MediaQuery.of(context).size.height * (MediaQuery.of(context).orientation == Orientation.portrait ? 0.3 : 0.2),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // InkWell(
              //   onTap: () {
              //     setState(() {
              //       isExpanded[1] = !isExpanded[1];
              //     });
              //   },
              //   child: Container(
              //     margin: const EdgeInsets.all(8),
              //     padding: const EdgeInsets.all(8),
              //     decoration: BoxDecoration(
              //       border: Border.all(
              //         color: Colors.black, // Color of the border
              //         width: 1.0, // Width of the border
              //       ),
              //       borderRadius: BorderRadius.circular(20),
              //     ),
              //     child: Column(
              //       children: [
              //         ListTile(
              //           leading: const Icon(FontAwesomeIcons.landmark,
              //               color: Colors.black),
              //           title: const Text("Banking"),
              //           trailing: RotatedBox(
              //             quarterTurns: isExpanded[1] ? 1 : 0,
              //             child: const IconButton(
              //               icon: Icon(
              //                 Icons.arrow_forward_ios,
              //                 color: Colors.black,
              //               ),
              //               onPressed: null,
              //             ),
              //           ),
              //         ),
              //         if (isExpanded[1]) // Additional content when expanded
              //           Padding(
              //             padding: const EdgeInsets.symmetric(horizontal: 16),
              //             child: Column(
              //               children: [
              //                 Text(
              //                   "Press The logo below to pay with Billplz.",
              //                   style: TextStyle(color: Colors.grey[800]),
              //                 ),
              //                 const SizedBox(height: 8),
              //                 GestureDetector(
              //                   onTap: () async {
              //                     debugPrint("User clicked the button!");
              //                     // const url = 'https://www.youtube.com/';
              //                     // if (await canLaunch(url)) {
              //                     //   await launch(url);
              //                     // } else {
              //                     //   throw 'Could not launch $url';
              //                     // }
              //                   },
              //                   child: const Icon(FontAwesomeIcons.landmark,
              //                       color: Colors.black),
              //                 ),
              //               ],
              //             ),
              //           ),
              //       ],
              //     ),
              //   ),
              // ),

              InkWell(
                onTap: () {
                  setState(() {
                    isExpanded[2] = !isExpanded[2];
                  });
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.black, // Color of the border
                      width: 1.0, // Width of the border
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(FontAwesomeIcons.moneyBill,
                            color: Colors.black),
                        title: const Text("Cash"),
                        trailing: RotatedBox(
                          quarterTurns: isExpanded[2] ? 1 : 0,
                          child: const IconButton(
                            icon: Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black,
                            ),
                            onPressed: null,
                          ),
                        ),
                      ),
                      if (isExpanded[2]) // Additional content when expanded
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              Text(
                                "Please prepare the change when you pay at counter.",
                                style: TextStyle(color: Colors.grey[800]),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ));
  }
}
