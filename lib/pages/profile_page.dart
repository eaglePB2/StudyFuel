import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/components/custom_menu_widget.dart';
import 'package:studyfuel/pages/profile_details_page.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  const SizedBox(height: 30),

                  // profile image
                  const Icon(
                    Icons.person,
                    size: 72,
                  ),

                  const SizedBox(height: 10),

                  // username
                  Text(
                    userData['username'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // user email
                  Text(
                    currentUser.email!,
                    textAlign: TextAlign.center,
                  ),

                  Container(
                    padding: const EdgeInsets.all(25),
                    margin: const EdgeInsets.symmetric(horizontal: 50),
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ProfileDetails(usersCollection: usersCollection, currentUser: currentUser, userData: userData)),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColorAlt,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text("Edit Profile",
                            style: TextStyle(
                              color: Colors.white,
                            )),
                      ),
                    ),
                  ),

                  const Divider(),
                  const SizedBox(height: 10),

                  // user details
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0),
                    child: Text(
                      "General",
                      style: GoogleFonts.bebasNeue(
                        fontSize: 24,
                      ),
                    ),
                  ),

                  // SettingsListItem(
                  //   title: 'Settings',
                  //   iconData: FontAwesomeIcons.cog,
                  //   onTap: () {},
                  // ),

                  // SettingsListItem(
                  //   title: 'Billing Details',
                  //   iconData: FontAwesomeIcons.wallet,
                  //   onTap: () {},
                  // ),

                  SettingsListItem(
                    title: 'Renew Password',
                    iconData: FontAwesomeIcons.keyboard,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const RenewPasswordForm()),
                      );
                    },
                  ),


                  SettingsListItem(
                    title: 'Common FAQ',
                    iconData: FontAwesomeIcons.question,
                    onTap: () {
                      Navigator.pushNamed(context, '/qnapage');
                    },
                  ),

                  SettingsListItem(
                    title: 'Logout',
                    textColor: Colors.red,
                    iconData: FontAwesomeIcons.arrowRight,
                    onTap: () async {
                      // Sign out the user
                      try {
                        await FirebaseAuth.instance.signOut();
                        if (!context.mounted) return;
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/authpage',
                          (route) => false,
                        );
                      } catch (e) {
                        debugPrint(
                            "[profile_page.dart] | Error logging out: $e");
                        // Handle error, if any
                      }
                    },
                  ),

                  const SizedBox(height: 10),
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
