<?php

namespace App\Http\Controllers;

use App\Models\Day;
use App\Models\Partner;
use App\Models\RestHours;
use Illuminate\Support\Arr;
use Illuminate\Http\Request;
use App\Models\BusinessHours;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;
use Illuminate\Support\Facades\Validator;

class PartnerController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $partners = Partner::with(['days', 'businesshour', 'resthour'])->get()->all();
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

        try {
            $validator = Validator::make(['image' => $request->base64String], [
                'image' => ['nullable','string', 'regex:/^data:image\/(?:jpeg|png|jpg|gif|svg);base64,([\w\/\+=]+)$/', 'max:600000'],
            ]);

            if ($validator->fails()) {
                // if validate failed, throw an exception
                $errors = $validator->errors()->all();
                $errors = implode('<br>', $errors);
                throw new \Exception($errors);
            }

            $request->validate([
                'partner_name' => ['required', 'string', 'max:255'],
                'email' => ['required', 'lowercase', 'regex:/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/','email', 'max:255', 'unique:partners,email'],
                'shop_name' => ['required', 'string', 'max:255', 'unique:partners,shop_name'],
                'shop_email' => ['required', 'email', 'max:255', 'unique:partners,shop_email'],
                'phone' => ['required', 'string', 'regex:/^[0-9]{1,11}$/', 'unique:partners,phone'],
                'shop_phone' => ['required', 'string', 'regex:/^[0-9]{1,11}$/', 'unique:partners,shop_phone'],
                'address' => ['required', 'string'],
                'tags' => ['required', 'array', 'present', 'max:255'],
                'is_sunday' => ['sometimes', 'boolean'],
                'is_monday' => ['sometimes', 'boolean'],
                'is_tuesday' => ['sometimes', 'boolean'],
                'is_wednesday' => ['sometimes', 'boolean'],
                'is_thursday' => ['sometimes', 'boolean'],
                'is_friday' => ['sometimes', 'boolean'],
                'is_saturday' => ['sometimes', 'boolean'],
                // 'business_start_time' => ['required', 'date_format:H:i'],
                // 'business_end_time' => ['required', 'date_format:H:i'],
                // 'rest_start_time' => ['required', 'date_format:H:i'],
                // 'rest_end_time' => ['required', 'date_format:H:i'],
            ]);

            if ($request->ajax()) {


                //Get the tags request
                $tags = $request->input('tags');
                //Convert the array into string with comma separated
                $tags = Arr::join($tags, ',');

                //Validate the time
                // $exceptions = [];
                // if ($request->business_start_time >= $request->business_end_time) {
                //     $exceptions[] = '<br>*Business start time must be earlier than business end time.';
                // }

                // if ($request->rest_start_time >= $request->rest_end_time) {
                //     $exceptions[] = '<br>*Rest start time must be earlier than rest end time.';
                // }

                // if ($request->business_start_time >= $request->rest_start_time && $request->business_start_time >= $request->rest_end_time) {
                //     $exceptions[] = '<br>*Business start time must be earlier than rest start time.';
                // }

                // if ($request->business_end_time <= $request->business_start_time || $request->business_end_time <= $request->rest_start_time) {
                //     $exceptions[] = '<br>*Business end time must be later than business start time and rest start time.';
                // }

                // if ($request->rest_start_time >= $request->business_end_time || $request->rest_start_time <= $request->business_start_time) {
                //     $exceptions[] = '<br>*Rest start time must be later than business start time and earlier than business end time.';
                // }

                // if ($request->rest_end_time <= $request->business_start_time || $request->rest_end_time > $request->business_end_time) {
                //     $exceptions[] = '<br>*Rest end time must be later than business start time and same or earlier than business end time.';
                // }

                // if (!empty($exceptions)) {
                //     throw new \Exception(implode(PHP_EOL, $exceptions));
                // }

                // Create New Partner in MySQL
                $partner = new Partner;

                if (isset($request->base64String)) {
                    $partner->addMediaFromBase64($request->base64String)->toMediaCollection('avatar');
                }else{
                    $partner->addMedia(public_path('images/default/Ecommerce-Shop-icon.png'))->toMediaCollection('avatar');
                }

                // Create New Partner in Firebase
                $auth = Firebase::project('merchantfuel')->auth();
                $userProperties = [
                    'email' => $request->input('email'),
                    'emailVerified' => false,
                    'password' => 'StudyFuelPartner123',
                    'displayName' => $request->input('shop_name'),
                    'disabled' => false,
                ];
                $createdUser = $auth->createUser($userProperties);

                $partner->partner_name = $request->input('partner_name');
                $partner->shop_name = $request->input('shop_name');
                $partner->email = $request->input('email');
                $partner->shop_email = $request->input('shop_email');
                $partner->phone = $request->input('phone');
                $partner->shop_phone = $request->input('shop_phone');
                $partner->address = $request->input('address');
                $partner->tags = $tags;
                $partner->firebase_token = $createdUser->uid;
                // Save partner
                $partner->save();

                $partnerID = Partner::where('firebase_token', $createdUser->uid)->first()->id;
                $partner = Partner::find($partnerID);
                $partner->partner_image = $partner->avatar->ori_img;
                $partner->random_code = md5($partner->id.$partner->firebase_token.now()->timestamp.'Jiasheng_fuel');

                // Save partner
                $partner->update();

                // Create a new day record in the database
                $day = new Day;
                $day->is_sunday = $request->input('is_sunday', false);
                $day->is_monday = $request->input('is_monday', false);
                $day->is_tuesday = $request->input('is_tuesday', false);
                $day->is_wednesday = $request->input('is_wednesday', false);
                $day->is_thursday = $request->input('is_thursday', false);
                $day->is_friday = $request->input('is_friday', false);
                $day->is_saturday = $request->input('is_saturday', false);

                $day->partner_id = $partner->id;

                // Save partner business's days
                $day->save();

                // Create business hours
                $businessHour = new BusinessHours;
                $businessHour->start_time = "08:00:00";
                $businessHour->end_time = "18:00:00";

                $businessHour->partner_id = $partner->id;

                $businessHour->save();

                // Create rest hours
                $restHour = new RestHours;
                $restHour->start_time = "14:00:00";
                $restHour->end_time = "15:00:00";

                $restHour->partner_id = $partner->id;

                $restHour->save();

                return response()->json(['success' => 'Partner added successfully.']);
            }
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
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
    public function update(Request $request, Partner $partner)
    {
        try {
            $validator = Validator::make(['image' => $request->base64String], [
                'image' => ['nullable', 'string', 'regex:/^data:image\/(?:jpeg|png|jpg|gif|svg);base64,([\w\/\+=]+)$/', 'max:600000'],
            ]);

            if ($validator->fails()) {
                // if validate failed, throw an exception
                $errors = $validator->errors()->all();
                $errors = implode(',', $errors);
                throw new \Exception($errors);
            }

            $validatedData = $request->validate([
                'partner_name' => ['required', 'string', 'max:255'],
                'email' => ['required', 'lowercase','regex:/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/','string', 'email', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                'shop_name' => ['required', 'string', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                'shop_email' => ['required', 'regex:/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/','string','email', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                'phone' => ['required', 'string','regex:/^[0-9]{1,11}$/', Rule::unique('partners')->ignore($partner->id)],
                'shop_phone' => ['required', 'string','regex:/^[0-9]{1,11}$/', Rule::unique('partners')->ignore($partner->id)],
                'address' => ['required', 'string'],
                'tags' => ['required', 'array', 'present', 'max:255'],
                'is_sunday' => ['sometimes', 'boolean'],
                'is_monday' => ['sometimes', 'boolean'],
                'is_tuesday' => ['sometimes', 'boolean'],
                'is_wednesday' => ['sometimes', 'boolean'],
                'is_thursday' => ['sometimes', 'boolean'],
                'is_friday' => ['sometimes', 'boolean'],
                'is_saturday' => ['sometimes', 'boolean'],
            ]);

            if ($request->ajax()) {

                //Get the tags request
                $tags = $request->input('tags');
                //Convert the array into string with comma separated
                $tags = Arr::join($tags, ',');

                    // Validate the time
                    $exceptions = [];
                    if ($request->business_start_time >= $request->business_end_time) {
                        $exceptions[] = '<br>*Business start time must be earlier than business end time.';
                    }

                    if ($partner->resthour[0]->is_break == true) {
                    if ($request->rest_start_time >= $request->rest_end_time) {
                        $exceptions[] = '<br>*Rest start time must be earlier than rest end time.';
                    }

                    if ($request->business_start_time >= $request->rest_start_time && $request->business_start_time >= $request->rest_end_time) {
                        $exceptions[] = '<br>*Business start time must be earlier than rest start time.';
                    }

                    if ($request->business_end_time <= $request->business_start_time || $request->business_end_time <= $request->rest_start_time) {
                        $exceptions[] = '<br>*Business end time must be later than business start time and rest start time.';
                    }

                    if ($request->rest_start_time >= $request->business_end_time || $request->rest_start_time <= $request->business_start_time) {
                        $exceptions[] = '<br>*Rest start time must be later than business start time and earlier than business end time.';
                    }

                    if ($request->rest_end_time <= $request->business_start_time || $request->rest_end_time > $request->business_end_time) {
                        $exceptions[] = '<br>*Rest end time must be later than business start time and same or earlier than business end time.';
                    }
                }
                if (!empty($exceptions)) {
                    throw new \Exception(implode(PHP_EOL, $exceptions));
                }
                //Update Partner in Firebase
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = $partner->firebase_token;
                $properties = [
                    'email' => $validatedData['email'],
                    'emailVerified' => false,
                    'displayName' => $validatedData['shop_name'],
                    'photoUrl' => 'http://www.example.com/12345678/photo.png',
                    'disabled' => false,
                ];
                $auth->updateUser($uid, $properties);

                if ($request->base64String != null) {
                    if (isset($partner->avatar)) {
                        $partner->clearMediaCollection('avatar');
                    }
                    $partner->addMediaFromBase64($request->base64String)->toMediaCollection('avatar');
                }
            }

            // Update Partner in MySQL
            $partner->partner_name = $validatedData['partner_name'];
            $partner->shop_name = $validatedData['shop_name'];
            $partner->email = $validatedData['email'];
            $partner->shop_email = $validatedData['shop_email'];
            $partner->phone = $validatedData['phone'];
            $partner->shop_phone = $validatedData['shop_phone'];
            $partner->address = $validatedData['address'];
            $partner->tags = $tags;

            // Save partner
            $partner->update();

            $partner = Partner::find($partner->id);
            $partner->partner_image = $partner->avatar->ori_img;

            // Save partner
            $partner->update();

            // Update the days record in the database
            $day = Day::where('partner_id', $partner->id)->first();
            $day->is_sunday = $request->input('is_sunday', false);
            $day->is_monday = $request->input('is_monday', false);
            $day->is_tuesday = $request->input('is_tuesday', false);
            $day->is_wednesday = $request->input('is_wednesday', false);
            $day->is_thursday = $request->input('is_thursday', false);
            $day->is_friday = $request->input('is_friday', false);
            $day->is_saturday = $request->input('is_saturday', false);

            // Save partner business's days
            $day->update();

            // Update business hours
            $businessHour = BusinessHours::where('partner_id', $partner->id)->first();
            $businessHour->start_time = $request->input('business_start_time');
            $businessHour->end_time = $request->input('business_end_time');
            $businessHour->update();

            $partner = Partner::find($partner->id);
            if ($partner->resthour[0]->is_break == true) {
            // Update rest hours
            $restHour = RestHours::where('partner_id', $partner->id)->first();
            $restHour->start_time = $request->input('rest_start_time');
            $restHour->end_time = $request->input('rest_end_time');
            $restHour->update();
            }
            return response()->json(['success' => 'Partner Updated successfully.']);
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Partner $partner)
    {
        try {

            $isProcessingOrder = $partner->orderItems->where('order_status_id', '<', 6);

            if ($isProcessingOrder->isNotEmpty()) {
                throw new \Exception('Partner cannot be deactivated because it has orders that need to proceed.');
            }

            //Delete Partner in Firebase
            $auth = Firebase::project('merchantfuel')->auth();
            $uid = Partner::find($partner->id)->firebase_token;
            $auth->disableUser($uid);

            // Delete Partner in MySQL
            $partner->delete();

            return response()->json(['success' => 'Partner Successfully Deactivated ']);
        } catch (\Exception $e) {

            $errorMessages[] = $e->getMessage();
            return response()->json(['errors' => $errorMessages],500);
        }
    }

    public function showTrash()
    {
        $partners = Partner::onlyTrashed()->get();
        return view('admin.partners.trash', compact('partners'));
    }

    public function restoreTrash($id)
    {
        try {
            // Restore Partner in MySQL
            $partnerTrashed = Partner::withTrashed()->find($id);
            $partnerTrashed->restore();

            //Delete Partner in Firebase
            $auth = Firebase::project('merchantfuel')->auth();
            $uid = $partnerTrashed->firebase_token;
            $auth->enableUser($uid);

            return response()->json(['success' => 'Partner Successfully Activated ']);
        } catch (\Exception $e) {
            $errorMessages[] = $e->getMessage();
            return response()->json(['errors' => $errorMessages]);
        }
    }
    public function resetpassword(Partner $partner)
    {
        try {

                //Update Partner in Firebase
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = $partner->firebase_token;
                $properties = [
                    'password' => 'StudyFuelPartner123',
                ];
                $auth->updateUser($uid, $properties);

            return response()->json(['success' => 'Password Reseted Successfully.']);
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }
}

