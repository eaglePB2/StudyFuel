import 'package:flutter/material.dart';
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

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final List<CartItem> cart = args['cart'];
    final double total = double.parse(args['grand_total']);
    print(cart);

    void showSuccessDialog() {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Payment Successful'),
            content: const Text('Thank you for your purchase!'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the alert
                  Navigator.pushNamed(context, '/activitypage');
                  cart.clear();
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }

    void showFailureDialog() {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Payment Failed'),
            content: const Text('Please Try Again.'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the alert
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }

    void onPaymentResult(bool success) {
      if (success) {
        showSuccessDialog();
      } else {
        showFailureDialog();
      }
    }

    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;
    return Scaffold(
        appBar: AppBar(
            title: const Text("Checkout"), backgroundColor: primaryColorAlt),
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              const SizedBox(height: 10),
              Container(
                alignment: Alignment.topLeft,
                margin: const EdgeInsets.only(left: 20),
                child: const Text(
                  "Self-Pickup Info",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize:20,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Column(
                children: [
                  Container(
                    width: double.maxFinite,
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Pickup address",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "This is the shop address.",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.maxFinite,
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "You may pick up your meal after 30 minutes.",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                ],
              ),
              const SizedBox(height: 10),

              Container(
                alignment: Alignment.topLeft,
                margin: const EdgeInsets.only(left: 20),
                child: const Text(
                  "Invoice Summary",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              Container(
                    width: double.maxFinite,
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 30),
              Container(
                alignment: Alignment.topLeft,
                margin: const EdgeInsets.only(left: 20),
                child: const Text(
                  "Payment Method",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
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
                        leading: Icon(FontAwesomeIcons.paypal,
                            color: (currentBrightness == Brightness.light)
                                ? primaryColorAlt
                                : primaryColor),
                        title: const Text("Paypal"),
                        trailing: RotatedBox(
                          quarterTurns: isExpanded[0] ? 1 : 0,
                          child: const IconButton(
                            icon: Icon(
                              Icons.arrow_forward_ios,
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
                              const Text(
                                "Press The logo below to pay with Paypal.",
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () async {
                                  final result =
                                      await PaypalPayment.startPaypalCheckout(
                                          context,
                                          total,
                                          cart,
                                          onPaymentResult);
                                },
                                child: Image.asset(
                                  "assets/payments/paypal.png",
                                  width: MediaQuery.of(context).size.width *
                                      (MediaQuery.of(context).orientation ==
                                              Orientation.portrait
                                          ? 0.3
                                          : 0.2),
                                  height: MediaQuery.of(context).size.height *
                                      (MediaQuery.of(context).orientation ==
                                              Orientation.portrait
                                          ? 0.3
                                          : 0.2),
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
              //       isExpanded[2] = !isExpanded[2];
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
              //           leading: const Icon(FontAwesomeIcons.moneyBill,
              //               color: Colors.black),
              //           title: const Text("Credits"),
              //           trailing: RotatedBox(
              //             quarterTurns: isExpanded[2] ? 1 : 0,
              //             child: const IconButton(
              //               icon: Icon(
              //                 Icons.arrow_forward_ios,
              //                 color: Colors.black,
              //               ),
              //               onPressed: null,
              //             ),
              //           ),
              //         ),
              //         if (isExpanded[2]) // Additional content when expanded
              //           Padding(
              //             padding: const EdgeInsets.symmetric(horizontal: 16),
              //             child: Column(
              //               children: [
              //                 Text(
              //                   "Please prepare the change when you pay at counter.",
              //                   style: TextStyle(color: Colors.grey[800]),
              //                   textAlign: TextAlign.center,
              //                 ),
              //               ],
              //             ),
              //           ),
              //       ],
              //     ),
              //   ),
              // ),
              const SizedBox(height: 10),
            ],
          ),
        ));
  }
}
