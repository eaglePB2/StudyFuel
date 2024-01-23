<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Member;
use App\Models\Rating;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class RatingController extends Controller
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
            $request->validate([
                'product_id' => ['required', 'integer', 'exists:products,id'],
                'order_item_id' => ['required', 'integer', 'exists:order_items,id'],
                'comment' => ['required', 'string'],
                'value' => ['required', 'integer', 'between:1,5']
            ]);

            $orderitems = OrderItem::where('id', $request->order_item_id)->first();
            $rating = Rating::where('order_item_id', $request->order_item_id)->first();
            if ($orderitems->order_status_id != 6) {
                throw new \Exception("Order Not Completed");
            } elseif ($orderitems == null) {
                throw new \Exception("Order Item Not Found");
            }elseif($orderitems->product_id != $request->product_id){
                throw new \Exception("Product Not Matched");
            }elseif($rating!= null){
                throw new \Exception("Rating only can be done once");
            }


            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $user = $auth->getUser($firebase_token);
                $member = Member::select('id','firebase_token')->where('firebase_token', $firebase_token)->first();
                if ($user->uid == $member->firebase_token) {
                    $rating = new Rating();
                    $rating->member_id = $member->id;
                    $rating->product_id = $request->product_id;
                    $rating->order_item_id = $request->order_item_id;
                    $rating->comment = $request->comment;
                    $rating->value = $request->value;
                    $rating->save();

                    return resp([], "Rating Created Successfully");
                } else {
                    return resp([], "Member Not Matched", false);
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
     * Display the specified resource.
     */
    public function show(Rating $rating)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Rating $rating)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Rating $rating)
    {
        //
        try {
            $validatedData = $request->validate([
                'comment' => ['required', 'string'],
                'value' => ['required', 'integer', 'between:1,5']
            ]);

            $orderitems = OrderItem::where('id', $request->order_item_id)->first();
            if ($orderitems->order_status_id != 6) {
                throw new \Exception("Order Not Completed");
            } elseif ($orderitems == null) {
                throw new \Exception("Order Item Not Found");
            }if($orderitems->product_id != $request->product_id){
                throw new \Exception("Product Not Matched");
            }

            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $user = $auth->getUser($firebase_token);
                $member = Member::select('id','firebase_token')->where('firebase_token', $firebase_token)->first();
                if ($user->uid == $member->firebase_token) {
                    $rating = Rating::where('id', $rating->id)->first();
                    if ($rating->member_id != $member->id) {
                        return resp([], "Member Not Matched", false);
                    }
                    $rating->comment = $validatedData['comment'];
                    $rating->value =  $validatedData['value'];
                    $rating->update();

                    return resp([], "Rating Updated Successfully");
                } else {
                    return resp([], "Member Not Matched", false);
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
    public function destroy(Rating $rating)
    {
        //
    }
}
