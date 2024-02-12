import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_paypal_checkout/flutter_paypal_checkout.dart';
import 'package:studyfuel/api/get_usertoken.dart';
import 'package:studyfuel/api/post_payment.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/main.dart';

class PaypalPayment {
  bool paymentSuccessful = false;

  static Future<void> startPaypalCheckout(
      BuildContext context,
      double totalAmount,
      List<CartItem> cart,
      Function(bool paymentSuccessful) onPaymentComplete) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => PaypalCheckout(
        sandboxMode: true,
        clientId: "REDACTED",
        secretKey: "REDACTED",
        returnURL: "/orderpage",
        cancelURL: "/cartpage",
        transactions: [
          {
            "amount": {
              "total": totalAmount.toStringAsFixed(
                  2), //total should be taken from shopping cart
              "currency": "MYR",
              "details": {
                "subtotal": totalAmount.toStringAsFixed(2)
                //"shipping": '0',
                //"shipping_discount": 0
              }
            },
            "description": "This is used for FYP Project.",
            "item_list": {
              "items": convertCartToPaypalFormat(cart),
            }
          }
        ],
        note: "Contact us for any questions on your order.",
        onSuccess: (Map<dynamic, dynamic> params) async {
          // Handle payment success
          print("onSuccess: $params");
          String? firebaseToken = await getUserToken.getFirebaseToken();

          params['data']['firebase_token'] = firebaseToken;
          params['data']['product'] = convertCartToPaypalFormat(cart);

          //log("onload: $params");
          var res = await PostPaymentApi().postData(params, 'order');
          var body = json.decode(res.body);
          print(body);
          if (body['success']) {
            print("[paypal.dart] | Payment Success!");
            onPaymentComplete(true);
          }
        },
        onError: (dynamic error) {
          // Handle payment error
              print("[paypal.dart] | Payment failed with following errors: $error");
          onPaymentComplete(false);
          Navigator.pushNamed(context, '/cartpage');
        },
        onCancel: () {
          // Handle payment cancellation
          print("\n\n\nCancelled!\n\n\n");
          onPaymentComplete(false);
          Navigator.pushNamed(context, '/cartpage');
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("Payment Cancelled"),
                content: const Text(
                    "Your payment has been cancelled. Please try again."),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("OK"),
                  )
                ],
              );
            },
          );
        },
      ),
    ));
  }

  static List<Map<String, dynamic>> convertCartToPaypalFormat(
      List<CartItem> cart) {
    return cart.map((CartItem item) {
      print(item.product_id);
      print("Upper is the data");
      return {
        "name": item.name,
        "quantity": item.quantity,
        "price": item.price.toString(),
        "currency": "MYR",
        "sku": item.product_id
      };
    }).toList();
  }
}
