import 'package:flutter/material.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/theme/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey[300],
        appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text("Checkout"),
            backgroundColor: primaryColorAlt),
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              const SizedBox(height: 10),
              const Text(
                "Placeholder",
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
                      child: const Column(
                        children: [
                          Text(
                            "Total Price",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "RM XX.XX",
                            style: TextStyle(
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
                          color: Colors.black, // Color of the border
                          width: 1.0, // Width of the border
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            "SubTotal",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "RM XX.XX",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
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
              Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.black, // Color of the border
                    width: 1.0, // Width of the border
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const ListTile(
                  leading: Icon(FontAwesomeIcons.paypal, color: Colors.black),
                  title: Text("Paypal"),
                  trailing: Icon(Icons.arrow_forward_ios),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.black, // Color of the border
                    width: 1.0, // Width of the border
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const ListTile(
                  leading: Icon(FontAwesomeIcons.landmark, color: Colors.black),
                  title: Text("Banking"),
                  trailing: Icon(Icons.arrow_forward_ios),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.black, // Color of the border
                    width: 1.0, // Width of the border
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const ListTile(
                  leading:
                      Icon(FontAwesomeIcons.moneyBill, color: Colors.black),
                  title: Text("Cash"),
                  trailing: Icon(Icons.arrow_forward_ios),
                ),
              ),

              const SizedBox(height: 10),

              // Sandbox Payment Start (WIP)
              Padding(
                padding: const EdgeInsets.all(25.0),
                child: CustomButton(label: "Continue   >", onTap: () {}),
              ),
            ],
          ),
        ));
  }
}
