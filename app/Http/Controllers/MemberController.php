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

            return response()->json(['success' => 'Member Successfully Deactivated ']);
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

            return response()->json(['success' => 'Member Successfully Activated ']);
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
