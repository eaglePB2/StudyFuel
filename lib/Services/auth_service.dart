import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  //Google sign in
  Future<User?> signInWithGoogle() async {
    //begin interactive sign in process
    final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();

    //obtain auth details from request
    final GoogleSignInAuthentication gAuth = await gUser!.authentication;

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

    // Set default username and bio if it's a new user
    if (isNewUser) {
      await FirebaseFirestore.instance
          .collection("Users")
          .doc(userCredential.user!.email)
          .set({
        'username': userCredential.user!.email!.split('@')[0],
        'mobile_number':
            "011-10332544", // Initialize empty bio
        // TODO: Add more fields as needed
      }).catchError((error) {
        print("Firestore Error: $error");
      });
    }

    return userCredential.user;
  }

  // Check if the user is a new user by checking Firestore collection
  Future<bool> checkIfNewUser(String email) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection("Users").doc(email).get();
    return !userDoc.exists;
  }
}
