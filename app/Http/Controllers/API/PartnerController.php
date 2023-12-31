<?php

namespace App\Http\Controllers\API;

use App\Models\Partner;
use Illuminate\Support\Arr;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class PartnerController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //bypass without column email and firebase_token
        // $partners =Partner::all();
        $partners = Partner::select(
            'id',
            'partner_name',
            'phone',
            'shop_email',
            'partner_image',
            'shop_name',
            'address',
            'tags',
            'created_at',
            'updated_at',
            'deleted_at'
        )->with('days')->withTrashed()->get()->all();
        return resp($partners, "Successfully");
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
    }

    /**
     * Display the specified resource.
     */
    public function show(Partner $partner)
    {
        //
        $partner = Partner::find($partner->id)->select(
            'id',
            'partner_name',
            'phone',
            'shop_email',
            'partner_image',
            'shop_name',
            'address',
            'tags',
            'created_at',
            'updated_at',
            'deleted_at'
        )->with('products','days')->get()->first()->toArray();

        return resp($partner, "Successfully");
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
    public function update(Request $request, Partner $partner)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = $partner->firebase_token;
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    $validatedData = $request->validate([
                        'partner_name' => ['required', 'string', 'max:255'],
                        'email' => ['required', 'lowercase', 'email', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                        'password' => ['required', 'string', 'min:8', 'confirmed'],
                        'shop_name' => ['required', 'string', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                        'shop_email' => ['required', 'email', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                        'phone' => ['required', 'string', 'max:11', Rule::unique('partners')->ignore($partner->id)],
                        'address' => ['required', 'string'],
                        // 'partner_image' => ['image', 'mimes:jpeg,png,jpg,gif,svg', 'max:2048'],
                        'tags' => ['required', 'array', 'present', 'max:255'],
                    ]);

                    //Get the tags request
                    $tags = $request->input('tags');
                    //Convert the array into string with comma separated
                    $tags = Arr::join($tags, ',');

                    //Update Partner in Firebase
                    $properties = [
                        'email' => $validatedData['email'],
                        'emailVerified' => false,
                        'displayName' => $validatedData['partner_name'],
                        'photoUrl' => 'http://www.example.com/12345678/photo.png',
                        'password' => $request->password,
                    ];
                    $auth->updateUser($uid, $properties);

                    // Update Partner in MySQL
                    $partner->partner_name = $validatedData['partner_name'];
                    $partner->shop_name = $validatedData['shop_name'];
                    $partner->email = $validatedData['email'];
                    $partner->shop_email = $validatedData['shop_email'];
                    $partner->phone = $validatedData['phone'];
                    $partner->address = $validatedData['address'];
                    // $partner->partner_image = $validatedData['partner_image'];
                    $partner->tags = $tags;

                    // Save partner
                    $partner->update();

                    return resp([], "Partner Update Successfully");
                }
                else {
                    return resp([], "Partner Not Matched",false);
                }
            } else {
                throw new \Exception("Unauthorized");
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
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Partner $partner)
    {
        //
    }
}
