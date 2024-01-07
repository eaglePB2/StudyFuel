import 'package:flutter/material.dart';
import 'package:merchantfuel/api/get_partner.dart'; // Import your PartnerApi class
import 'package:merchantfuel/authentication/forgot_password_page.dart';
import 'package:merchantfuel/components/custom_button.dart';
import 'package:merchantfuel/theme/colors.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RenewPasswordPage extends StatelessWidget {
  const RenewPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Renew Password'),
        backgroundColor: primaryColorAlt,
      ),
      body: const RenewPasswordForm(),
    );
  }
}

class RenewPasswordForm extends StatefulWidget {
  const RenewPasswordForm({super.key});

  @override
  _RenewPasswordFormState createState() => _RenewPasswordFormState();
}

class _RenewPasswordFormState extends State<RenewPasswordForm> {
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController repeatPasswordController =
      TextEditingController();

  String? oldPasswordErrorMessage;
  String? newPasswordErrorMessage;
  String? repeatPasswordErrorMessage;

  bool oldPasswordVerify = false;
  bool newPasswordVerify = false;
  bool repeatPasswordVerify = false;

  List<bool> requirementVerifications = List.generate(5, (index) => false);

  @override
  void initState() {
    super.initState();

    oldPasswordVerify = false;
    newPasswordVerify = false;
    repeatPasswordVerify = false;

    validateOld(oldPasswordController.text);
    validateNew(newPasswordController.text);
    validateRepeat(repeatPasswordController.text);
  }

  void validateOld(String password) {
    setState(() {
      // Validate description
      if (oldPasswordController.text.isEmpty) {
        oldPasswordErrorMessage = "Please enter password.";
        oldPasswordVerify = false;
      } else {
        // Clear error message if description is provided
        oldPasswordErrorMessage = null;
        oldPasswordVerify = true;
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
      if (newPasswordController.text.isEmpty) {
        newPasswordErrorMessage = "Please enter password.";
        newPasswordVerify = false;
      } else {
        // Clear error message if description is provided
        newPasswordErrorMessage = null;
        newPasswordVerify = true;
      }
    });
  }

  void validateRepeat(String password) {
    setState(() {
      // Validate description
      if (repeatPasswordController.text == newPasswordController.text) {
        repeatPasswordErrorMessage = null;
        repeatPasswordVerify = true;
      } else {
        // Clear error message if description is provided
        repeatPasswordErrorMessage =
            "The repeat password should be same as old password.";
        repeatPasswordVerify = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Renew Password'),
          backgroundColor: primaryColorAlt,
        ),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: oldPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                      hintText: 'Type the old password.',
                      labelText: 'Old Password'),
                  onChanged: validateOld,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Icon(
                      oldPasswordVerify ? null : Icons.close,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      oldPasswordErrorMessage != null
                          ? 'Please enter your password.'
                          : '',
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: newPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New Password'),
                  onChanged: validateNew,
                ),
                Column(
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
                const SizedBox(height: 10),
                TextField(
                  controller: repeatPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                      hintText: 'Enter password same as the new password.',
                      labelText: 'Repeat Password'),
                  onChanged: validateRepeat,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Icon(
                      repeatPasswordVerify ? null : Icons.close,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      repeatPasswordErrorMessage != null
                          ? 'The repeated password should be same \nas the new password.'
                          : '',
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CustomButton(
                  label: 'Submit',
                  disabled: !(oldPasswordVerify &&
                      requirementVerifications.every((status) => status) &&
                      repeatPasswordVerify),
                  onTap: () async {
                    // Validate old passwords is correct
                    await checkOldPassword();

                    if (oldPasswordVerify) {
                      //proceed to update password in Firestore
                      await updatePassword();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'The password has been changed successfully!'),
                        ),
                      );
                    } else {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'The old password is mismatch with our records.'),
                        ),
                      );
                    }

                    // For now, let's print the entered values
                    debugPrint('Old Password: ${oldPasswordController.text}');
                    debugPrint('New Password: ${newPasswordController.text}');
                    debugPrint(
                        'Repeat Password: ${repeatPasswordController.text}');
                  },
                ),
                // Forgot Password?
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ForgotPasswordPage()),
                    );
                  },
                  child: const Text("Forgot password?"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> checkOldPassword() async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
              email: FirebaseAuth.instance.currentUser!.email!,
              password: oldPasswordController.text);

      // If the sign-in is successful, the old password is correct
      setState(() {
        oldPasswordVerify = true;
        oldPasswordErrorMessage = null;
      });
    } on FirebaseAuthException {
      // If sign-in fails, update the error message
      setState(() {
        oldPasswordVerify = false;
        oldPasswordErrorMessage = "Old password is incorrect.";
      });
    }
  }

  Future<void> updatePassword() async {
  try {
    await FirebaseAuth.instance.currentUser!.updatePassword(newPasswordController.text);
  } on FirebaseAuthException catch (e) {
    // Handle the FirebaseAuthException, e.g., show an error message to the user
    debugPrint('Error updating password: $e');
  }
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
