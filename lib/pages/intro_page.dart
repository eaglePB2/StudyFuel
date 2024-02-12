import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/components/custom_button.dart';
import 'package:studyfuel/pages/profile_details_page.dart';
import 'package:studyfuel/theme/colors.dart';

class IntroPage extends StatelessWidget {
  const IntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser!;

    //all user
    final usersCollection = FirebaseFirestore.instance.collection("Users");

    return Scaffold(
        body: Padding(
      padding: const EdgeInsets.all(25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const SizedBox(height: 25),

          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Study',
                  style: GoogleFonts.bebasNeue(
                      fontSize: 32, color: primaryColorAlt),
                ),
                TextSpan(
                  text: 'Fuel',
                  style:
                      GoogleFonts.bebasNeue(fontSize: 32, color: primaryColor),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          //icon
          Padding(
            padding: const EdgeInsets.all(50.0),
            child: Image.asset('assets/rice.png'),
          ),

          const SizedBox(height: 25),

          //title
          Text("Welcome to StudyFuel!",
              style: GoogleFonts.bebasNeue(
                fontSize: 44,
              )),

          const SizedBox(height: 10),

          //subtitle
          const Text(
              "Feel the taste of ordering first, receive better from anywhere and anytime!",
              style: TextStyle(
                height: 2,
              )),

          const SizedBox(height: 25),

          //get started button
          CustomButton(
            label: "Get Started   >",
            onTap: () {
              FirebaseFirestore.instance
                  .collection("Users")
                  .doc(currentUser?.email)
                  .get()
                  .then((DocumentSnapshot snapshot) {
                if (snapshot.exists) {
                  Map<String, dynamic>? userData =
                      snapshot.data() as Map<String, dynamic>?;

                  if (userData != null &&
                      userData.containsKey('mobile_number') &&
                      userData['mobile_number'] == "010-00000000") {
                    // Mobile number not edited, redirect to profile page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ProfileDetails(
                              usersCollection: usersCollection,
                              currentUser: currentUser,
                              userData: userData)),
                    );
                  } else {
                    // Navigate to menu page
                    Navigator.pushNamed(context, '/basepage');
                  }
                }
              }).catchError((error) {
                // Handle error
                debugPrint("Error fetching user data: $error");
              });
            },
          ),
        ],
      ),
    ));
  }
}
