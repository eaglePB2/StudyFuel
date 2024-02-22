import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/Services/auth_service.dart';
import 'package:studyfuel/api/register_member.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_textfield.dart';
import 'package:studyfuel/components/square_tile.dart';
import 'package:studyfuel/theme/colors.dart';

class RegisterPage extends StatefulWidget {
  final Function()? onTap;
  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  //text editing controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();

  String? emailErrorMessage = "";
  String? passwordErrorMessage = "";
  String? mobileErrorMessage = "";
  String? confirmPasswordErrorMessage = "";

  List<bool> requirementVerifications = List.generate(5, (index) => false);

  final RegExp emailRegex = RegExp(
    r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$',
  );

  bool passwordVerify = false;

  final RegExp mobileRegex = RegExp(r'/^01[0123456789]?\d{7,8}$');

  void validateEmail(String email) {
    setState(() {
      // Validate email
      if (emailController.text.isEmpty ||
          !emailRegex.hasMatch(emailController.text)) {
        emailErrorMessage = "Email is not correct";
      } else {
        // Clear error message if email is correct
        emailErrorMessage = null;
      }
    });
  }

  void notNullPassword(String password) {
    setState(() {
      //Validate password
      // ignore: unrelated_type_equality_checks
      if (passwordController.text.isEmpty || passwordController == "") {
        passwordErrorMessage = "Please type the password.";
      } else {
        // Clear error message if email is correct
        passwordErrorMessage = null;
      }
    });
  }

  void comparePassword(String password) {
    setState(() {
      //Validate password
      if (passwordController.text != confirmPasswordController.text) {
        confirmPasswordErrorMessage = "Password do not match.";
      } else {
        // Clear error message if email is correct
        confirmPasswordErrorMessage = null;
      }
    });
  }

  void validatePhoneNumber(String mobile) {
    setState(() {
      //Validate mobile number
      if (mobileNumberController.text.isEmpty || !RegExp(r'^01\d{8,9}$').hasMatch(mobile)) {
        mobileErrorMessage =
            "The mobile number is only supported on Malaysia Region.";
      } else {
        // Clear error message if email is correct
        mobileErrorMessage = null;
      }
    });
  }

  void validateNew(String password) {
    setState(() {
      // Reset verification status
      requirementVerifications = List.generate(5, (index) => false);

      // Validate capital letter
      requirementVerifications[0] = RegExp(r'[A-Z]').hasMatch(password);
      // Validate small letter
      requirementVerifications[1] = RegExp(r'[a-z]').hasMatch(password);
      // Validate number
      requirementVerifications[2] = RegExp(r'\d').hasMatch(password);
      // Validate symbol
      requirementVerifications[3] =
          RegExp(r'[!@#$%^&*()_+=-`:;<>,.?/~]').hasMatch(password);
      // Validate at least 8 characters
      requirementVerifications[4] = password.length >= 8;

      // Validate description
      if (passwordController.text.isEmpty) {
        passwordErrorMessage = "Please enter password.";
        passwordVerify = false;
      } else {
        // Clear error message if description is provided
        passwordErrorMessage = null;
        passwordVerify = true;
      }
    });
  }

  //user sign up
  void signUserUp() async {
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
          'mobile_number': mobileNumberController.text, // Initialize empty bio
        }).catchError((e) {
          debugPrint("[register_page.dart] | Firestore Error: $e");
        });

        await RegisterApi().registerMember();
      }
    } on FirebaseAuthException catch (e) {
      // Show error message
      showErrorMessage(e.code);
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
                const SizedBox(height: 5),
                const Text(
                  'Your registration has to be:',
                  style: TextStyle(
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),

                // Input email
                CustomTextField(
                  controller: emailController,
                  hintText: 'Email Address',
                  obscureText: false,
                  onChanged: validateEmail,
                ),

                Container(
                  margin: const EdgeInsets.only(left: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Display error icon based on the emailErrorMessage
                      Icon(
                        emailErrorMessage != null ? Icons.close : null,
                        color: emailErrorMessage != null ? Colors.red : null,
                      ),
                      const SizedBox(width: 8),
                      // Display corresponding message
                      Text(
                        emailErrorMessage != null
                            ? 'Your email format is incorrect.'
                            : '',
                        style: TextStyle(
                          color: emailErrorMessage != null ? Colors.red : null,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Input password
                CustomTextField(
                  controller: passwordController,
                  hintText: 'Password',
                  obscureText: true,
                  onChanged: validateNew,
                ),

                Container(
                  margin: const EdgeInsets.only(left: 20),
                  child: Column(
                    children: [
                      const Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text("The password should contains: "),
                          ]),
                      for (int i = 0; i < requirementVerifications.length; i++)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(
                              requirementVerifications[i]
                                  ? Icons.check
                                  : Icons.close,
                              color: requirementVerifications[i]
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              getRequirementDescription(i),
                              style: TextStyle(
                                color: requirementVerifications[i]
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                //confirm password
                CustomTextField(
                  controller: confirmPasswordController,
                  hintText: 'Confirm Password',
                  obscureText: true,
                  onChanged: comparePassword,
                ),
                const SizedBox(height: 10),

                Container(
                  margin: const EdgeInsets.only(left: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Display error icon based on the emailErrorMessage
                      Icon(
                        confirmPasswordErrorMessage != null
                            ? Icons.close
                            : null,
                        color: confirmPasswordErrorMessage != null
                            ? Colors.red
                            : null,
                      ),
                      const SizedBox(width: 8),
                      // Display corresponding message
                      Text(
                        confirmPasswordErrorMessage != null
                            ? 'Your repeated password is unmatch.'
                            : '',
                        style: TextStyle(
                          color: confirmPasswordErrorMessage != null
                              ? Colors.red
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),

                //mobile number
                CustomTextField(
                  controller: mobileNumberController,
                  hintText: 'Mobile Number',
                  obscureText: false,
                  onChanged: validatePhoneNumber,
                ),
                const SizedBox(height: 10),
                Container(
                  margin: const EdgeInsets.only(left: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Display error icon based on the emailErrorMessage
                      Icon(
                        mobileErrorMessage != null ? Icons.close : null,
                        color: mobileErrorMessage != null ? Colors.red : null,
                      ),
                      const SizedBox(width: 8),
                      // Display corresponding message
                      Text(
                        mobileErrorMessage != null
                            ? 'Your Mobile Number is empty, \n or it doesn\'t follow Malaysian region.'
                            : '',
                        style: TextStyle(
                          color: mobileErrorMessage != null
                              ? Colors.red
                              : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

                // Register button
                CustomButton(
                    onTap: signUserUp,
                    label: "Register",
                    disabled: (passwordController.text !=
                            confirmPasswordController.text ||
                        passwordController.text.isEmpty ||
                        emailController.text.isEmpty ||
                        !emailRegex.hasMatch(emailController.text) ||
                        mobileErrorMessage != null)),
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

                // Login using GOOGLE
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    //google button
                    SquareTile(
                        onTap: () => AuthService().signInWithGoogle(),
                        imagePath: 'assets/google.png'),

                    const SizedBox(width: 25),

                    //apple button
                    //SquareTile(onTap: () {}, imagePath: 'assets/apple.png'),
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

  // Helper function to get requirement description
  String getRequirementDescription(int index) {
    switch (index) {
      case 0:
        return 'At least 1 capital letter';
      case 1:
        return 'At least 1 small letter';
      case 2:
        return 'At least 1 number';
      case 3:
        return 'At least 1 symbol';
      case 4:
        return 'At least 8 characters';
      default:
        return '';
    }
  }
}
