import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:studyfuel/models/shop.dart';
import 'package:studyfuel/pages/cart_page.dart';
import 'package:studyfuel/pages/menu_page.dart';
import 'authentication/login_or_register_page.dart';
import 'pages/intro_page.dart';

void main() {
  runApp(ChangeNotifierProvider(
    create: (context) => Shop(),
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Poppins'),
        // home: const LoginOrRegisterPage(),
        home: const IntroPage(),
        routes: {
          '/intropage': (context) => const IntroPage(),
          '/menupage': (context) => const MenuPage(),
          '/cartpage': (context) => const CartPage(),
        });
  }
}
