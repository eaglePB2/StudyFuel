<?php

namespace App\Http\Controllers;

use App\Models\Member;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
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
