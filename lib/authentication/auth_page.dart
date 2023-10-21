import 'package:flutter/material.dart';
import 'package:studyfuel/authentication/login_or_register_page.dart';
import 'login_page.dart';
import '../pages/home_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LoginOrRegisterPage();
  }
}