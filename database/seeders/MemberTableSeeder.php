<?php

namespace Database\Seeders;

use App\Models\Member;
use Illuminate\Database\Seeder;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;

class MemberTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $auth = Firebase::project('studyfuel')->auth();
        $usersAuth = $auth->listUsers();

        $firestore = app('firebase.firestore');
        $database = $firestore->database();
        $usersFirestore = $database->collection('Users')->documents();

        foreach ($usersAuth as $userAuth) {
            $userEmail = $userAuth->email;

            // Find the corresponding Firestore document based on the email
            $userFirestore = null;
            foreach ($usersFirestore as $document) {
                $documentName = basename($document->name());

                // Extract email from the document name
                $documentEmail = basename($documentName);

                if ($documentEmail === $userEmail) {
                    $userFirestore = $document;
                    break; // Exit the loop after finding the document
                }
            }

            if ($userFirestore) {
                $member = [
                    'firebase_token' => $userAuth->uid,
                    'username' => $userFirestore->data()['username'],
                    'email' => $userEmail,
                    'bio' => $userFirestore->data()['bio'] ?? "This user is lazy, didn't leave any bio...", // Assuming "bio" is a field in Firestore
                    'phone' => $userFirestore->data()['mobile_number'] ?? null,
                    'created_at' => $userAuth->metadata->createdAt,
                    'updated_at' => $userFirestore->updateTime()->get(),
                ];

                // Insert member data into the 'member' table
                Member::insert($member);
            }
        }


    }
}
