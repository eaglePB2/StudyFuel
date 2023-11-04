import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/components/custom_footer.dart';
import 'package:studyfuel/components/custom_textbox.dart';
import 'package:studyfuel/theme/colors.dart';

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
  Future<void> editField(String field) async {
    String newValue = "";
    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
                backgroundColor: Colors.grey[700],
                title: Text(
                  "Edit $field",
                  style: const TextStyle(color: Colors.white),
                ),
                content: TextField(
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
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
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),

                  //save
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(newValue),
                    child: const Text(
                      "Save",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ]));

                //Update firestore time!
                if (newValue.trim().isNotEmpty) {
                  // update if changed value
                  await usersCollection.doc(currentUser.email).update({field: newValue});
                }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Profile Page"), backgroundColor: primaryColorAlt),
      body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("Users")
              .doc(currentUser.email)
              .snapshots(),
          builder: (context, snapshot) {
            print("Document ID: ${currentUser.email}");
            //grab user data, if applicable
            if (snapshot.hasData) {
              print("Data Found!");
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
                    text: userData['username'],
                    sectionName: "Username",
                    onPressed: () => editField('username'),
                  ),

                  // bio
                  CustomTextBox(
                    text: userData['bio'],
                    sectionName: "Your Bio",
                    onPressed: () => editField('bio'),
                  ),

                  const SizedBox(height: 50),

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
                    label: "Logout your Account",
                    onTap: () async {
                      // Sign out the user
                      try {
                        await FirebaseAuth.instance.signOut();
                        // Navigate to the cart page after successful logout
                      } catch (e) {
                        print("Error logging out: $e");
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
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: 3, // Set the default selected index
        onTabChange: (index) {
          print(index);
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/menupage');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/cartpage');
              break;
          }
        },
      ),
    );
  }
}
