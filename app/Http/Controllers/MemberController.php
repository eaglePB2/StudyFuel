<?php

namespace App\Http\Controllers;

use App\Models\Member;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class MemberController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $members = Member::withTrashed()->get();
        $auth = Firebase::project('studyfuel')->auth();
        $usersAuth = $auth->listUsers();

        $firestore = app('firebase.firestore');
        $database = $firestore->database();

        // Fetch user data for all members in a single query
        $membersEmails = collect($members)
            ->pluck('email')
            ->toArray();
        $usersFirestore = $database->collection('Users')->documents($membersEmails);

        foreach ($members as $member) {
            $userEmail = $member->email;

            // Find the corresponding Firestore document based on the email
            $userFirestore = null;
            foreach ($usersFirestore as $document) {
                $documentEmail = basename($document->name());
                if ($documentEmail === $userEmail) {
                    $userFirestore = $document;
                    break; // Exit the loop after finding the document
                }
            }

            if ($userFirestore) {
                // Compare existing data with new data
                $userData = $userFirestore->data();
                $newPhone = $userData['mobile_number'] ?? null;
                $newUsername = $userData['username'] ?? null;
                $newBio = $userData['bio'] ?? "This user is lazy, didn't leave any bio...";

                // Check if an update is needed
                if ($member->phone !== $newPhone || $member->username !== $newUsername || $member->bio !== $newBio) {
                    $member = Member::find($member->id);
                    // Update the user's information
                    $member->phone = $newPhone;
                    $member->username = $newUsername;
                    $member->bio = $newBio;

                    $member->update();
                }
            }
        }
        // Retrieve all members
        $members = Member::withTrashed()->get();
        return view('admin.members.index', compact('members'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Member $member)
    {
        try {
            //Delete Partner in Firebase
            $auth = Firebase::project('studyfuel')->auth();
            $uid = Member::find($member->id)->firebase_token;
            $auth->disableUser($uid);

            // Soft delete the member
            $member->delete();

            return response()->json(['success' => 'Member deleted successfully']);
        } catch (\Exception $e) {
            $errorMessages[] = $e->getMessage();
            return response()->json(['errors' => $errorMessages]);
        }
    }

    /**
     * Restore the trashed member.
     */
    public function restoreTrash($id)
    {
        try {
            // Restore the trashed member
            $memberTrashed = Member::withTrashed()->find($id);

            // Restore the member in Firebase
            $auth = Firebase::project('studyfuel')->auth();
            $uid = $memberTrashed->firebase_token;
            $auth->enableUser($uid);

            $memberTrashed->restore();

            return response()->json(['success' => 'Member restored successfully']);
        } catch (\Exception $e) {
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }
}
