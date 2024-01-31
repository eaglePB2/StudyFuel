import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:studyfuel/components/custom_textbox.dart';
import 'package:studyfuel/theme/colors.dart';

class ProfileDetails extends StatefulWidget {
  final User currentUser;
  final Map<String, dynamic> userData;
  final CollectionReference<Map<String, dynamic>> usersCollection;
  const ProfileDetails(
      {super.key,
      required this.currentUser,
      required this.userData,
      required this.usersCollection});

  @override
  State<ProfileDetails> createState() => _ProfileDetailsState();
}

class _ProfileDetailsState extends State<ProfileDetails> {
  final GlobalKey<_ProfileDetailsState> _key =
      GlobalKey<_ProfileDetailsState>();

  //edit field
  Future<void> editField(String field, {bool onlyNumbers = false}) async {
    String newValue = "";
    bool savePressed = false;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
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
            inputFormatters:
                onlyNumbers ? [FilteringTextInputFormatter.digitsOnly] : null,
            decoration: InputDecoration(
              hintText: "Enter new $field",
              hintStyle: const TextStyle(color: Colors.grey),
            ),
            onChanged: (value) {
              newValue = value;
            },
          ),
          actions: [
            // Cancel
            TextButton(
              onPressed: () {
                savePressed = false;
                Navigator.pop(context);
              },
              child: const Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),

            // Save
            if (newValue.isNotEmpty)
              TextButton(
                onPressed: () async {
                  savePressed = true;
                  Navigator.of(context).pop(newValue);

                  // Update firestore time!
                  if (validateInput(newValue, onlyNumbers)) {
                    // update if changed value
                    await widget.usersCollection
                        .doc(widget.currentUser.email)
                        .update({field: newValue});

                    // Trigger a rebuild of the widget
                    _key.currentState?.refreshPage();
                  }
                },
                child: const Text(
                  "Save",
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // Function to refresh the page
  void refreshPage() {
    setState(() {});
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
      appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Edit Profile"),
          backgroundColor: primaryColorAlt),
      body: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Form(
            key: GlobalKey<FormState>(),
            child: Column(
              children: [
                // username
                CustomTextBox(
                  text: widget.userData['username'],
                  sectionName: "Username",
                  onPressed: () => editField('username'),
                ),

                // phone number
                CustomTextBox(
                  text: widget.userData['mobile_number'] ?? "empty",
                  sectionName: "Your Phone Number",
                  onPressed: () =>
                      editField('mobile_number', onlyNumbers: true),
                ),
              ],
            ),
          )),
    );
  }
}
