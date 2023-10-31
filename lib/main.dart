// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:studyfuel/pages/home_page.dart';
import 'package:studyfuel/pages/menu_page.dart';
import 'authentication/login_or_register_page.dart';
import 'pages/intro_page.dart';

void main() {
  runApp(const MyApp());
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
        '/intropage': (conext) => const IntroPage(),
        '/menupage': (conext) => const MenuPage(),
      }
    );
  }
}
