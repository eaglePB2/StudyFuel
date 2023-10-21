// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:studyfuel/pages/home_page.dart';
import 'authentication/login_or_register_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Poppins'),
      // home: const LoginOrRegisterPage(),
      home: const HomePage(),
    );
  }
}
