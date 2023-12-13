<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Member;
use Illuminate\Http\Request;
use Kreait\Laravel\Firebase\Facades\Firebase;

class MemberController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        //
        $firebase_token = $request->firebase_token;
        if ($firebase_token != null) {
            $auth = Firebase::project('studyfuel')->auth();
            $user = $auth->getUser($firebase_token);
            if ($user != null) {
                if (Member::where('firebase_token', $firebase_token)->doesntExist()) {
                    $member = new Member();
                    $member->firebase_token = $user->uid;
                    $member->username = $request->username;
                    $member->email = $user->email;
                    $member->phone = $request->mobile_number;
                    $member->photo_url = $user->photoUrl;
                    $member->created($user->metadata->createdAt);
                    $member->updated($user->metadata->passwordUpdatedAt);
                    $member->save();
                }
                return resp([], "Successfully");
            }
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Member $member)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Member $member)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Member $member)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Member $member)
    {
        //
    }
}
