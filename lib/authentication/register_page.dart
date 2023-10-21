// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_textfield.dart';

class RegisterPage extends StatefulWidget {
  final Function()? onTap;

  const RegisterPage({Key? key, required this.onTap}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  //text editing controllers
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  //sign user up function
  void signUserUp() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey[300],
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child:
                        Image.asset('assets/logo.png', width: 128, height: 128),
                  ),
                  const SizedBox(height: 5),
                  // Greetings
                  Text(
                    'Not a member?',
                    style: GoogleFonts.bebasNeue(
                      fontSize: 36,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'We Gotchu! Register your details here.',
                    style: TextStyle(
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 25),
                  // Input email
                  CustomTextField(
                    controller: usernameController,
                    hintText: 'Email Address',
                    obscureText: false,
                  ),
                  // Input Password
                  const SizedBox(height: 10),
                  // Input email
                  CustomTextField(
                    controller: passwordController,
                    hintText: 'Password',
                    obscureText: true,
                  ),
                  SizedBox(height: 10),
                  CustomTextField(
                    controller: passwordController,
                    hintText: 'Confirm Password',
                    obscureText: true,
                  ),
                  SizedBox(height: 10),
                  // Register button
                  CustomButton(
                    onTap: signUserUp,
                    label: "register",
                  ),
                  SizedBox(height: 10),
                  // Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Already a member? ",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: widget.onTap,
                        child: const Text("Log in Here",
                            style: TextStyle(
                              color: Color.fromARGB(255, 139, 195, 74),
                              fontWeight: FontWeight.bold,
                            )),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}
