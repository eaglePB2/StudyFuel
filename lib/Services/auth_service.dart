import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:studyfuel/api/register_member.dart';

class AuthService {
  //Google sign in
  Future<User?> signInWithGoogle() async {
    // Sign out any previously signed-in Google account
    await GoogleSignIn().signOut();

    //begin interactive sign in process
    final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();

    if (gUser == null) {
      // User canceled sign-in, return null
      return null;
    }

    //obtain auth details from request
    final GoogleSignInAuthentication gAuth = await gUser.authentication;

    //create new credentials for user
    final credential = GoogleAuthProvider.credential(
      accessToken: gAuth.accessToken,
      idToken: gAuth.idToken,
    );

    // Sign in with credential
    UserCredential userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);

    // Check if the user is a new user (not already in Firestore)
    bool isNewUser = await checkIfNewUser(userCredential.user!.email ?? "");

    // Set default username and mobile number if it's a new user
    if (isNewUser) {
      await FirebaseFirestore.instance
          .collection("Users")
          .doc(userCredential.user!.email)
          .set({
        'username': userCredential.user!.email!.split('@')[0],
        'mobile_number':
            "010-00000000",
      }).catchError((error) {
        debugPrint("Firestore Error: $error");
      });
    }
      await RegisterApi().registerMember();

    return userCredential.user;
  }

  // Check if the user is a new user by checking Firestore collection
  Future<bool> checkIfNewUser(String email) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection("Users").doc(email).get();
    return !userDoc.exists;
  }
}
