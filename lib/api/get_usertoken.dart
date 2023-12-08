import 'package:firebase_auth/firebase_auth.dart';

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
        print('User not signed in');
        return null;
      }
    } catch (e) {
      print('Error getting Firebase token: $e');
      return null;
    }
  }
}
