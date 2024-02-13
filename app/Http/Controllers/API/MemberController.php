<?php

namespace App\Http\Controllers\API;

use App\Models\Member;
use Illuminate\Http\Request;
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
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    $firestore = app('firebase.firestore');
                    $database = $firestore->database();
                    $userFirestore = $database->collection('Users')->document($user->email);
                    $userData = $userFirestore->snapshot()->data();

                    if (Member::where('firebase_token', $firebase_token)->doesntExist()) {
                        $member = new Member();
                        $member->firebase_token = $user->uid;
                        $member->username = $userData['username'];
                        $member->email = $user->email;
                        $member->phone = $userData['mobile_number'] ?? null;
                        $member->created_at =$user->metadata->createdAt;
                        $member->updated_at = $user->metadata->passwordUpdatedAt;
                        $member->save();
                        return resp([], "Successfully");
                    } else {
                        return resp([], "User Already Exist", false);
                    }
                } else {
                    return resp([], "User Not Matched", false);
                }
            } else {
                return resp([], "Unauthorized", false);
            }
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
                $errorMessage = implode(', ', $errorMessages);
            } else {
                $errorMessages[] = $e->getMessage();
                $errorMessage = implode(', ', $errorMessages);
            }
            return resp([], $errorMessage, false);
            // return response()->json(['errors' => $errorMessages], 500);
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
    public function update(Request $request)
    {
        //
        try{
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    $firestore = app('firebase.firestore');
                    $database = $firestore->database();
                    $userFirestore = $database->collection('Users')->document($user->email);
                    $userData = $userFirestore->snapshot()->data();

                    if (Member::where('firebase_token', $firebase_token)->exists()) {
                        $member = Member::where('firebase_token', $firebase_token)->first();
                        $member->firebase_token = $user->uid;
                        $member->username = $userData['username'];
                        $member->email = $user->email;
                        $member->phone = $userData['mobile_number'] ?? null;
                        $member->created($user->metadata->createdAt);
                        $member->updated($user->metadata->passwordUpdatedAt);
                        $member->update();
                        return resp([], "Successfully");
                    }
                } else {
                    return resp([], "User Not Matched", false);
                }
            } else {
                return resp([], "Unauthorized", false);
            }
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
                $errorMessage = implode(', ', $errorMessages);
            } else {
                $errorMessages[] = $e->getMessage();
                $errorMessage = implode(', ', $errorMessages);
            }
            return resp([], $errorMessage, false);
            // return response()->json(['errors' => $errorMessages], 500);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Member $member)
    {
        //
    }
}
