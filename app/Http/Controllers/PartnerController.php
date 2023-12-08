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

        if ($request->ajax()){

            //Get the tags request
            $tags = $request->input('tags');
            //Convert the array into string with comma separated
            $tags = Arr::join($tags, ',');

            //debug
            // return response()->json($tags);

            $auth = Firebase::project('merchantfuel')->auth();
            $userProperties = [
                'email' => 'test@gmail.com',
                'emailVerified' => false,
                'phoneNumber' => '+11234567890',
                'password' => 'StudyfuelPartner123',
                'displayName' => 'Studyfuel Partner',
                'photoUrl' => 'http://www.example.com/12345678/photo.png',
                'disabled' => false,
            ];
            $createdUser = $auth->createUser($userProperties);

            // Create New Partner
            $partner = new Partner;
            $partner->partner_name = $request->input('partner_name');
            $partner->shop_name = $request->input('shop_name');
            // $partner->email = $request->input('email');
            $partner->shop_email = $request->input('shop_email');
            $partner->phone = $request->input('phone');
            $partner->address = $request->input('address');
            $partner->tags = $tags;
            $partner->firebase_token = $createdUser->uid;


            // Save partner
            $partner->save();

            return response($partner);
        }else
        {
            return response()->json(['error' => 'Unauthorised'], 401);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Partner $partner)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Partner $partner)
    {
        //

        return response()->json($partner);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Partner $partner)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Partner $partner)
    {
        //
    }
}
