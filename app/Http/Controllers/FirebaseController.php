<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Kreait\Firebase\Factory;
use App\Http\Controllers\Controller;
use App\Models\Member; // Make sure to adjust the model namespace based on your application structure
use Kreait\Laravel\Firebase\Facades\Firebase;

class FirebaseController extends Controller
{
    public function authenticateAndInsert(Request $request)
    {
        try {
            // Initialize Firebase Admin SDK
            $serviceAccount = Firebase::fromJsonFile(config('firebase.projects.studyfuel.credentials'));
            $firebase = (new Factory)
                ->withServiceAccount($serviceAccount)
                ->create();

            // Authenticate the Firebase token
            $idToken = $request->input('idToken'); // Assuming the ID token is sent in the request
            $verifiedIdToken = $firebase->getAuth()->verifyIdToken($idToken);

            // Get member data from Firebase Authentication
            $uid = $verifiedIdToken->getClaim('sub');
            $email = $verifiedIdToken->getClaim('email');

            // Fetch additional member data from Firestore (adjust path accordingly)
            $firestore = $firebase->getFirestore();
            $docRef = $firestore->database()->collection('users')->document($uid);
            $memberData = $docRef->snapshot()->data();

            // Insert data into MySQL database
            $member = new member();
            $member->firebasetoken = $uid;
            $member->email = $email;
            $member->phone = $memberData['phone'] ?? null; // Adjust to your Firestore schema
            $member->bio = $memberData['bio'] ?? null;     // Adjust to your Firestore schema
            $member->save();

            return response()->json(['message' => 'member data inserted successfully']);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
}
