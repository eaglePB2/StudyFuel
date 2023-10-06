// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey[100],
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Image.asset('assets/logo.png', width: 156, height: 156),
                ),
                SizedBox(height: 5),
                // Greetings
                Text(
                  'Welcome Back!',
                  style: GoogleFonts.bebasNeue(
                    fontSize: 36,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Please log in before using StudyFuel.',
                  style: TextStyle(
                    fontSize: 20,
                  ),
                ),
                SizedBox(height: 25),
                // Input email
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      border: Border.all(color: Colors.white),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20.0),
                      child: TextField(
                          decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Email Address',
                      )),
                    ),
                  ),
                ),
                // Input Password
                SizedBox(height: 10),
                // Input email
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      border: Border.all(color: Colors.white),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20.0),
                      child: TextField(
                          obscureText: true,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Password',
                          )),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                // Login button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 8, 93, 177),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                        child: Text('Login',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ))),
                  ),
                ),
                SizedBox(height: 5),
                // Forgot Password?
                Text("Forgot password?"),
                SizedBox(height: 25),
                // Register
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Not a member? ",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("Register Now",
                        style: TextStyle(
                          color: Colors.lightGreen[500],
                          fontWeight: FontWeight.bold,
                        ))
                  ],
                ),

                // Login using GOOGLE
              ],
            ),
          ),
        ));
  }
}
