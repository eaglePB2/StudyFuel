// ignore_for_file: camel_case_types

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class getUserToken {
  static Future<String?> getFirebaseToken() async {
    try {
      // Get the current user
      User? user = FirebaseAuth.instance.currentUser;

      // Check if the user is signed in
      if (user != null) {
        // Get the ID token
        String? idToken = user.uid;

        // Return the ID token
        return idToken;
      } else {
        debugPrint('User not signed in');
        return null;
      }
    } catch (e) {
      debugPrint('Error getting Firebase token: $e');
      return null;
    }
  }
}
