<?php

namespace App\Http\Controllers;

use App\Models\Partner;
use Illuminate\Support\Arr;
use Illuminate\Http\Request;
use Kreait\Firebase\Request\CreateUser;
use Kreait\Laravel\Firebase\Facades\Firebase;

class PartnerController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $partners = Partner::all();
        return view('admin.partners.index', compact('partners'));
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
        // $request->validate([
        //     'partner_name' => 'required|string|max:255',
        //     'shop_name' => 'required|string|max:255',
        //     'shop_email' => 'required|email|max:255',
        //     'phone' => 'required|string|max:20',
        //     'address' => 'required|string',
        //     // 'partner_image' => 'image|mimes:jpeg,png,jpg,gif,svg|max:2048', // Example validation for image
        //     'tags' => 'required|string|max:255',
        // ]);

        if ($request->ajax()) {

            //Get the tags request
            $tags = $request->input('tags');
            //Convert the array into string with comma separated
            $tags = Arr::join($tags, ',');

            //debug
            // return response()->json($tags);

            // Create New Partner in Firebase
            $auth = Firebase::project('merchantfuel')->auth();
            $userProperties = [
                'email' => $request->input('email'),
                'emailVerified' => false,
                'phoneNumber' => $request->input('phone'),
                'password' => $request->input('address'),
                'displayName' => $request->input('partner_name'),
                'photoUrl' => 'http://www.example.com/12345678/photo.png',
                'disabled' => false,
            ];
            $createdUser = $auth->createUser($userProperties);

            // Create New Partner in MySQL
            $partner = new Partner;
            $partner->partner_name = $request->input('partner_name');
            $partner->shop_name = $request->input('shop_name');
            // $partner->email = $request->input('email');
            $partner->shop_email = $request->input('shop_email');
            $partner->phone = $request->input('phone');
            $partner->address = $request->input('address');
            // $partner->partner_image = $request->input('partner_image');
            $partner->tags = $tags;
            $partner->firebase_token = $createdUser->uid;


            // Save partner
            $partner->save();

            return response()->json(['success' => 'Partner added successfully.']);
        } else {
            return response()->json(['error' => 'Unauthorised'], 401);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Partner $partner)
    {
        //
        return view('admin.partners.view', compact('partner'));
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Partner $partner)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request)
    {
        //Update Partner in Firebase
        $auth = Firebase::project('merchantfuel')->auth();
        $uid = 'some-uid';
        $properties = [
            'email' => $request->input('email'),
            'emailVerified' => false,
            'phoneNumber' => $request->input('phone'),
            'password' => $request->input('address'),
            'displayName' => $request->input('partner_name'),
            'photoUrl' => 'http://www.example.com/12345678/photo.png',
            'disabled' => false,
        ];
        $auth->updateUser($uid, $properties);

        // Update Partner in MySQL
        $partner = Partner::find($request->id);
        $partner->partner_name = $request->input('partner_name');
        $partner->shop_name = $request->input('shop_name');
        $partner->email = $request->input('email');
        $partner->shop_email = $request->input('shop_email');
        $partner->phone = $request->input('phone');
        $partner->address = $request->input('address');
        // $partner->partner_image = $request->input('partner_image');
        $partner->tags = $request->input('tags');
        $partner->firebase_token = $request->input('firebase_token');

        // update partner
        $partner->update();

        return response('Updated Successfully');
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Partner $partner)
    {
        //Delete Partner in Firebase
        $auth = Firebase::project('merchantfuel')->auth();
        $uid = Partner::find($partner->id)->firebase_token;
        $auth->disableUser($uid);

        // Delete Partner in MySQL
        $partner->delete();

        return response()->json(['message' => 'Partner deleted successfully']);
    }
}
