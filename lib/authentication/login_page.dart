import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/Services/auth_service.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_textfield.dart';
import 'package:studyfuel/components/square_tile.dart';
import 'package:studyfuel/theme/colors.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  final Function()? onTap;
  const LoginPage({super.key, this.onTap});
  //const LoginPage({Key? key, required this.onTap}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  //text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String errorMessage = "";

  //user sign in
  void signUserIn() async {
    // show loading circle
    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    //try to sign in
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );
      //pop the loading circle
      if (!context.mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      //pop the loading circle
      Navigator.pop(context);

      //show error message
      showErrorMessage(e.code);
      setState(() {});
    }
  }

  //Error Notification
  void showErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        errorMessage = 'Invalid Email';
        break;
      case 'wrong-password':
        errorMessage = 'Invalid Password';
        break;
      default:
        errorMessage = 'Invalid Email or Password. Please try again.';
    }

    // showDialog(
    //   context: context,
    //   builder: (context) {
    //     return AlertDialog(
    //       backgroundColor: const Color.fromARGB(255, 240, 237, 243),
    //       title: Center(
    //         child:
    //             Text(errorMessage, style: const TextStyle(color: Colors.black)),
    //       ),
    //     );
    //   },
    // );
  }

  void navigateToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPasswordPage()),
    );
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
                  'Welcome Back!',
                  style: GoogleFonts.bebasNeue(
                    fontSize: 36,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Please log in before using StudyFuel.',
                  style: TextStyle(
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 25),

                //Text(function(), TextStyle...)

                // Input email
                CustomTextField(
                  controller: emailController,
                  hintText: 'Email Address',
                  obscureText: false,
                ),
                const SizedBox(height: 10),

                // Input Password
                CustomTextField(
                  controller: passwordController,
                  hintText: 'Password',
                  obscureText: true,
                ),
                const SizedBox(height: 10),

                Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),

                const SizedBox(height: 10),

                // Login button
                CustomButton(
                  onTap: signUserIn,
                  label: "login",
                ),
                const SizedBox(height: 10),

                /* Forgot Password?
                Text(
                  "Forgot password?",
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 10),
                */

                // Forgot Password?
                TextButton(
                  onPressed: navigateToForgotPassword,
                  child: const Text("Forgot password?"),
                ),
                const SizedBox(height: 10),

                // Register
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Not a member? ",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text("Register Now",
                          style: TextStyle(
                            color: primaryColorAlt,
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

                // Login using GOOGLE or APPLE
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    //google button
                    SquareTile(
                      onTap: () => AuthService().signInWithGoogle(),
                      imagePath: 'assets/google.png'
                      ),

                    const SizedBox(width: 25),

                    //apple button
                    SquareTile(
                      onTap: (){},
                      imagePath: 'assets/apple.png'
                      ),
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
