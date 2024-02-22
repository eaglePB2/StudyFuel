import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:studyfuel/api/update_member.dart';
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

  @override
  void initState() {
    super.initState();

    // Check if the mobile number needs to be updated
    if (widget.userData.containsKey('mobile_number') &&
        widget.userData['mobile_number'] == "010-00000000") {
      // Show alert that the user needs to update their phone number first
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await showErrorMessage("You need to update your phone number first.");
      });
    }
  }

  //edit field
  Future<void> editField(String field, String initialValue,
      {bool onlyNumbers = false}) async {
    String newValue = initialValue;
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
            controller: TextEditingController(text: newValue),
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

                    await UpdateApi().updateMember();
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
                    editField(
                        'mobile_number', widget.userData['mobile_number'] ?? "",
                        onlyNumbers: true);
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
      leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
      automaticallyImplyLeading: false,
      title: const Text("Edit Profile"),
      backgroundColor: primaryColorAlt
    ),
    body: StreamBuilder<DocumentSnapshot>(
      stream: widget.usersCollection.doc(widget.currentUser.email).snapshots(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text('No data found!'));
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Form(
            key: GlobalKey<FormState>(),
            child: Column(
              children: [
                // username
                CustomTextBox(
                  text: userData['username'] ?? '',
                  sectionName: "Username",
                  onPressed: () => editField('username', userData['username'] ?? ""),
                ),

                // phone number
                CustomTextBox(
                  text: userData['mobile_number'] ?? "empty",
                  sectionName: "Your Phone Number",
                  onPressed: () => editField('mobile_number', userData['mobile_number'] ?? "", onlyNumbers: true),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

}
