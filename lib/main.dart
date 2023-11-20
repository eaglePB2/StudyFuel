import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:merchantfuel/models/shop.dart';
import 'package:merchantfuel/pages/base_page.dart';
import 'package:merchantfuel/pages/cart_page.dart';
import 'package:merchantfuel/pages/checkout_page.dart';
import 'package:merchantfuel/pages/menu_page.dart';
import 'package:merchantfuel/pages/profile_page.dart';
import 'pages/intro_page.dart';
import 'package:merchantfuel/authentication/auth_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => Shop(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Poppins'),
        home: const AuthPage(),
        routes: {
          '/authpage': (context) => const AuthPage(),
          '/intropage': (context) => const IntroPage(),
          '/menupage': (context) => const MenuPage(),
          '/cartpage': (context) => const CartPage(),
          '/profilepage': (context) => const ProfilePage(),
          '/basepage': (context) => const BasePage(),
          '/checkoutpage': (context) => const CheckoutPage(),
        },
      ),
    ),
  );

  //Only for Debugging Status
  FirebaseAuth.instance.authStateChanges().listen((User? user) {
    if (user == null) {
      print('User is currently signed out!');
    } else {
      print('User is signed in!');
    }
  });
}
