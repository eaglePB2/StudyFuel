import 'package:flutter/material.dart';
import 'package:studyfuel/screens/home_page.dart';
import 'screens/login_page.dart'; // Import the LoginPage class

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login Page',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: false ? HomePage() : LoginPage(), // Use the LoginPage widget
      routes: {
        '/home': (context) => const HomePage(), // Add the route
        '/login': (context) => const LoginPage(), // Add the route
      },
    );
  }
}
