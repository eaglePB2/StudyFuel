import 'package:flutter/material.dart';
import 'package:flutter_paypal_checkout/flutter_paypal_checkout.dart';
import 'package:studyfuel/models/cart_item.dart';
import 'package:studyfuel/pages/checkout_page.dart';

class PaypalPayment {
  static Future<void> startPaypalCheckout(
      BuildContext context, double totalAmount, List<CartItem> cart) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => PaypalCheckout(
        sandboxMode: true,
        clientId: "REDACTED",
        secretKey: "REDACTED",
        returnURL: "success.snippetcoder.com",
        cancelURL: "cancel.snippetcoder.com",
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
            "description": "The payment transaction description.",
            "item_list": {
              "items": convertCartToPaypalFormat(cart),
            }
          }
        ],
        note: "Contact us for any questions on your order.",
        onSuccess: (Map params) async {
          print("onSuccess: $params");
        },
        onError: (error) {
          print("onError: $error");
          Navigator.pop(context);
        },
        onCancel: () {
          print('cancelled:');
        },
      ),
    ));
  }

  static List<Map<String, dynamic>> convertCartToPaypalFormat(
      List<CartItem> cart) {
    return cart.map((CartItem item) {
      return {
        "name": item.name,
        "quantity": item.quantity,
        "price": item.price.toString(),
        "currency": "MYR",
      };
    }).toList();
  }
}
