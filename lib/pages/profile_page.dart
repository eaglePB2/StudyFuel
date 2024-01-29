import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_textbox.dart';
import 'package:studyfuel/theme/colors.dart';
import 'package:studyfuel/authentication/renew_password.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  //user
  final currentUser = FirebaseAuth.instance.currentUser!;

  //all user
  final usersCollection = FirebaseFirestore.instance.collection("Users");

  //edit field
  Future<void> editField(String field, {bool onlyNumbers = false}) async {
    String newValue = "";
    bool savePressed = false;

    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
                backgroundColor: Colors.grey[900],
                title: Text(
                  "Edit $field",
                  style: const TextStyle(color: Colors.white),
                ),
                content: TextField(
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  keyboardType:
                      onlyNumbers ? TextInputType.number : TextInputType.text,
                  inputFormatters: onlyNumbers
                      ? [FilteringTextInputFormatter.digitsOnly]
                      : null,
                  decoration: InputDecoration(
                    hintText: "Enter new $field",
                    hintStyle: const TextStyle(color: Colors.grey),
                  ),
                  onChanged: (value) {
                    newValue = value;
                  },
                ),
                actions: [
                  //cancel
                  TextButton(
                    onPressed: () =>
                        {savePressed = false, Navigator.pop(context)},
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),

                  //save
                  TextButton(
                    onPressed: () => {
                      savePressed = true,
                      Navigator.of(context).pop(newValue)
                    },
                    child: const Text(
                      "Save",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ]));

    //Update firestore time!
    if (savePressed && validateInput(newValue, onlyNumbers)) {
      // update if changed value
      await usersCollection.doc(currentUser.email).update({field: newValue});
    }
  }

  bool validateInput(String value, bool onlyNumbers) {
    if (onlyNumbers) {
      // Validation for mobile number using the provided regex
      RegExp mobileNumberRegex = RegExp(r'0(1[0-9]{1,2})?[0-9]{9,10}$');
      if (!mobileNumberRegex.hasMatch(value)) {
        // Show error message
        showErrorMessage("Mobile number is incorrect");
        return false;
      }
    }
    return true;
  }

  Future<void> showErrorMessage(String message) async {
    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text(
                "Error",
                style: TextStyle(color: Colors.white),
              ),
              content: Text(
                message,
                style: const TextStyle(color: Colors.red),
              ),
              actions: [
                // OK button
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close the error dialog
                    editField('mobile_number', onlyNumbers: true);
                  },
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Profile Page"),
          backgroundColor: primaryColorAlt),
      body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("Users")
              .doc(currentUser.email)
              .snapshots(),
          builder: (context, snapshot) {
            // debugPrint("[profile_page.dart] | Document ID: ${currentUser.email}");
            //grab user data, if applicable
            if (snapshot.hasData) {
              // debugPrint("[profile_page.dart] | Data Found!");
              final userData = snapshot.data!.data() as Map<String, dynamic>;
              return ListView(
                children: [
                  const SizedBox(height: 50),

                  // profile image
                  const Icon(
                    Icons.person,
                    size: 72,
                  ),

                  const SizedBox(height: 10),

                  // user email
                  Text(
                    currentUser.email!,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 50),

                  // user details
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0),
                    child: Text(
                      "My Details",
                      style: GoogleFonts.bebasNeue(
                        fontSize: 24,
                      ),
                    ),
                  ),

                  // username
                  CustomTextBox(
                    text: userData['username'] ?? "hi",
                    sectionName: "Username",
                    onPressed: () => editField('username'),
                  ),

                  // phone number
                  CustomTextBox(
                    text: userData['mobile_number'] ?? "empty",
                    sectionName: "Your Phone Number",
                    onPressed: () =>
                        editField('mobile_number', onlyNumbers: true),
                  ),

                  const SizedBox(height: 30),

                  // user details
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0),
                    child: Text(
                      "Others",
                      style: GoogleFonts.bebasNeue(
                        fontSize: 24,
                      ),
                    ),
                  ),

                  CustomButton(
                    label: "Frequently Asked Questions",
                    onTap: () {
                      Navigator.pushNamed(context, '/qnapage');
                    },
                  ),

                  const SizedBox(height: 10),

                  CustomButton(
                label: "Renew Password",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const RenewPasswordForm()),
                  );
                },
              ),

              const SizedBox(height: 10),

                  CustomButton(
                    label: "Logout your Account",
                    onTap: () async {
                      // Sign out the user
                      try {
                        await FirebaseAuth.instance.signOut();
                        if (!context.mounted) return;
                        Navigator.pushNamedAndRemoveUntil(
                            context, '/authpage', (route) => false);
                      } catch (e) {
                        debugPrint("[profile_page.dart] | Error logging out: $e");
                        // Handle error, if any
                      }
                    },
                  ),

                  const SizedBox(height: 50),
                ],
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Unknown error \n${snapshot.error}'),
              );
            }

            return const Center(
              child: CircularProgressIndicator(),
            );
          }),
    );
  }
}
