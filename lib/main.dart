import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:studyfuel/Services/notification.dart';
import 'package:studyfuel/models/shop.dart';
import 'package:studyfuel/pages/base_page.dart';
import 'package:studyfuel/pages/cart_page.dart';
import 'package:studyfuel/pages/checkout_page.dart';
import 'package:studyfuel/pages/menu_page.dart';
import 'package:studyfuel/pages/order_page.dart';
import 'package:studyfuel/pages/profile_page.dart';
import 'package:studyfuel/pages/q_n_a.dart';
import 'pages/intro_page.dart';
import 'package:studyfuel/authentication/auth_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'Services/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Notificate.initialize(flutterLocalNotificationsPlugin);

  runApp(const MyApp());


  //Only for Debugging Status
  FirebaseAuth.instance.authStateChanges().listen((User? user) {
    if (user == null) {
      debugPrint('User is currently signed out!');
    } else {
      debugPrint('User is signed in!');
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;
    return ChangeNotifierProvider(
      create: (context) => Shop(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: currentBrightness,
          fontFamily: 'Poppins'
          ),
        home: const AuthPage(),
        routes: {
          '/authpage': (context) => const AuthPage(),
          '/intropage': (context) => const IntroPage(),
          '/menupage': (context) => const MenuPage(),
          '/cartpage': (context) => const CartPage(),
          '/orderpage': (context) => const OrderPage(),
          '/profilepage': (context) => const ProfilePage(),
          '/basepage': (context) => const BasePage(currentIndex: 0),
          '/activitypage': (context) => const BasePage(currentIndex: 1),
          '/checkoutpage': (context) => const CheckoutPage(),
          '/qnapage': (context) => const QNA(),
        },
      ),
    );
  }
}
