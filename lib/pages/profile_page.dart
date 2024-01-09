import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:merchantfuel/api/upload_partner_image.dart';
import 'package:merchantfuel/authentication/renew_password.dart';
import 'package:merchantfuel/components/custom_button.dart';
import 'package:merchantfuel/pages/view_profile_page.dart';
import 'package:merchantfuel/theme/colors.dart';
import 'package:merchantfuel/api/get_partner.dart'; // Import your PartnerApi class

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final currentUser = FirebaseAuth.instance.currentUser!;

  late XFile uploadedImagePath = XFile('');
  String base64Image = "";

  Future<void> _pickImage(int id) async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatioPresets: [
          CropAspectRatioPreset.square,
        ],
        aspectRatio: const CropAspectRatio(
            ratioX: 1, ratioY: 1), // Fixed square aspect ratio
        uiSettings: [
          AndroidUiSettings(
              toolbarTitle: 'Crop the image to 1:1.',
              toolbarColor: primaryColor,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true),
          IOSUiSettings(
            title: 'Crop the image to 1:1.',
          ),
        ],
        compressFormat:
            ImageCompressFormat.jpg, // You can change this based on your needs
      );

      if (croppedFile != null) {
        final bytes = await croppedFile.readAsBytes();
        base64Image = base64Encode(bytes);
        var res = await UploadPartnerImageApi.postData(
            'partner/$id/uploadImage', base64Image);
        var body = json.decode(res);
        debugPrint(res);

        if (body['success'] == true) {
          // If the post is successful, refresh the data here
          setState(() {
            uploadedImagePath = XFile(croppedFile.path);
          });
        }
      }
    }
  }

  Future<void> editField(String field) async {
    String newValue = "";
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
          decoration: InputDecoration(
            hintText: "Enter new $field",
            hintStyle: const TextStyle(color: Colors.grey),
          ),
          onChanged: (value) {
            newValue = value;
          },
        ),
        actions: [
          // cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),

          // save
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(newValue);
              //await refreshData();
            },
            child: const Text(
              "Save",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    // // Update firestore time!
    // if (newValue.trim().isNotEmpty) {
    //   // update if changed value
    //   await PartnerApi.updatePartnerField(currentUser.email!, field, newValue);
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Profile Page"),
        backgroundColor: primaryColorAlt,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: PartnerApi.getPartnerData('partner/show'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('User data not found'),
            );
          }

          final userData = snapshot.data!;

          print(userData);

          return ListView(
            children: [
              const SizedBox(height: 50),

              // profile image
              Stack(
                alignment: Alignment.center,
                children: [
                  // profile image
                  Container(
                    child: userData["data"]["partner_image"] != null
                        ? Image.network(
                            userData["data"]["partner_image"],
                            width: 72,
                            height: 72,
                            // Add other image-related properties as needed
                          )
                        : const Icon(
                            Icons.person,
                            size: 72,
                          ),
                  ),
                  // edit icon
                  Positioned(
                    top: MediaQuery.of(context).orientation ==
                            Orientation.portrait
                        ? MediaQuery.of(context).size.height * -0.02
                        : MediaQuery.of(context).size.height * -0.04,
                    right: MediaQuery.of(context).orientation ==
                            Orientation.portrait
                        ? MediaQuery.of(context).size.width * 0.35
                        : MediaQuery.of(context).size.width * 0.43,
                    child: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Upload Image'),
                            content: const Text(
                                'Do you want to upload a new image?'),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  _pickImage(userData["data"]["id"]);
                                  Navigator.pop(context); // Close the dialog
                                },
                                child: const Text('Yes'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context); // Close the dialog
                                },
                                child: const Text('No'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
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
                  "Accounts",
                  style: GoogleFonts.bebasNeue(
                    fontSize: 24,
                  ),
                ),
              ),

              CustomButton(
                label: "View your account",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            PartnerDetailsPage(partnerData: userData)),
                  );
                },
              ),

              const SizedBox(height: 50),

              // user details
              Padding(
                padding: const EdgeInsets.only(left: 25.0),
                child: Text(
                  "Account & Security",
                  style: GoogleFonts.bebasNeue(
                    fontSize: 24,
                  ),
                ),
              ),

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

              const SizedBox(height: 20),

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
                    print("Error logging out: $e");
                    // Handle error, if any
                  }
                },
              ),

              const SizedBox(height: 50),
            ],
          );
        },
      ),
    );
  }
}
