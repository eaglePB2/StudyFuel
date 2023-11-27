import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_textfield.dart';
import 'package:studyfuel/components/square_tile.dart';

class RegisterPage extends StatefulWidget {
  final Function()? onTap;
  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  //text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  String errorMessage = "";

  //user sign up
  void signUserUp() async {
    // show loading circle
    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    RegExp emailRegex = RegExp(
      r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$',
    );

    if (!emailRegex.hasMatch(emailController.text)) {
      // pop the loading circle
      Navigator.pop(context);

      // show error notification
      errorMessage = "Email is not correct";
      //showErrorMessage(errorMessage);

      setState(() {});

      // Early return to stop the rest of the code
      return;
    }

    // Check if passwords match
    if (passwordController.text != confirmPasswordController.text) {
      // pop the loading circle
      Navigator.pop(context);

      // show error notification
      errorMessage = "Passwords do not match.";
      //showErrorMessage(errorMessage);
      setState(() {});

      // Early return to stop the rest of the code
      return;
    }

    if (passwordController.text.isEmpty) {
      // pop the loading circle
      Navigator.pop(context);

      // show error notification
      errorMessage = "Please type the password.";
      //showErrorMessage(errorMessage);
      setState(() {});

      // Early return to stop the rest of the code
      return;
    }

    // try to sign up
    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );

      if (userCredential.user != null) {
        await FirebaseFirestore.instance
            .collection("Users")
            .doc(userCredential.user!.email)
            .set({
          'username': emailController.text.split('@')[0],
          'bio':
              "This user is lazy, didn't leave any bio...", // Initialize empty bio
          // TODO: Add more fields as needed
        }).catchError((error) {
          print("Firestore Error: $error");
        });
      }
    } on FirebaseAuthException catch (e) {
      // Show error message
      showErrorMessage(e.code);
    } finally {
      // Pop the loading circle
      Navigator.pop(context);
    }
  }

  //Error Notification
  void showErrorMessage(String message) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: const Color.fromARGB(255, 249, 248, 250),
            title: Center(
              child: Text(message, style: const TextStyle(color: Colors.black)),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          );
        });
  }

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
                const Text(
                  'We Gotchu! Register your details here.',
                  style: TextStyle(
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 25),

                // Input email
                CustomTextField(
                  controller: emailController,
                  hintText: 'Email Address',
                  obscureText: false,
                ),
                const SizedBox(height: 10),

                // Input password
                CustomTextField(
                  controller: passwordController,
                  hintText: 'Password',
                  obscureText: true,
                ),
                const SizedBox(height: 10),

                //confirm password
                CustomTextField(
                  controller: confirmPasswordController,
                  hintText: 'Confirm Password',
                  obscureText: true,
                ),
                const SizedBox(height: 10),

                Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),

                // Register button
                CustomButton(
                  onTap: signUserUp,
                  label: "Register",
                ),
                const SizedBox(height: 8),

                // Login
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already a member? ",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: const Text("Login Here",
                          style: TextStyle(
                            color: Color.fromARGB(255, 139, 195, 74),
                            fontWeight: FontWeight.bold,
                          )),
                    )
                  ],
                ),

                // or continue with
                const SizedBox(height: 25),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Row(
                    children: [
                      Expanded(
                          child:
                              Divider(thickness: 0.5, color: Colors.grey[400])),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Text('Or continue with',
                            style: TextStyle(color: Colors.grey[700])),
                      ),
                      Expanded(
                          child:
                              Divider(thickness: 0.5, color: Colors.grey[400])),
                    ],
                  ),
                ),

                // Login using GOOGLE
                const SizedBox(height: 25),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    //google button
                    SquareTile(imagePath: 'assets/google.png'),

                    SizedBox(width: 25),

                    //apple button
                    SquareTile(imagePath: 'assets/apple.png'),
                  ],
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
