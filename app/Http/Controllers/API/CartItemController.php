<?php

namespace App\Http\Controllers\API;

use Exception;
use Carbon\Carbon;
use App\Models\Member;
use App\Models\Product;
use App\Models\CartItem;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class CartItemController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                //Check the user is exist in firebase or not
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if (Member::where('firebase_token', $firebase_token)->doesntExist()) {
                        $firestore = app('firebase.firestore');
                        $database = $firestore->database();
                        $usersFirestore = $database->collection('Users')->documents();

                        // Find the corresponding Firestore document based on the email
                        $userFirestore = null;
                        foreach ($usersFirestore as $document) {
                            $documentName = basename($document->name());

                            // Extract email from the document name
                            $documentEmail = basename($documentName);

                            if ($documentEmail === $user->email) {
                                $userFirestore = $document;
                                break; // Exit the loop after finding the document
                            }
                        }
                        $member = new Member();
                        $member->firebase_token = $user->uid;
                        $member->email = $user->email;
                        if ($userFirestore) {
                            $userData = $userFirestore->data();
                            $member->phone = $userData['mobile_number'];
                            $member->username = $userData['username'];
                        }
                        $member->created_at($user->metadata->createdAt);
                        $member->updated_at($user->metadata->passwordUpdatedAt);
                        $member->save();
                    }

                    //Action
                    $member = Member::where('firebase_token', $firebase_token)->first();
                    $cartItem = CartItem::where('member_id', $member->id)
                        ->select('id', 'product_id', 'product_quantity')
                        ->with(['products' => function($query) {
                            // You can add more conditions or select statements here if needed
                            $query->with('partner:id,shop_name,address,shop_phone');
                        }])
                        ->get()->toArray();
                    if ($cartItem == null) {
                        return resp([], "Looks like you haven't added any items to your cart yet");
                    }
                    return resp($cartItem, "Successfully");
                } else {
                    return resp([], "User Not Matched", false);
                }
            }
            return resp([], "Unauthorized", false);
        } catch (\Exception $e) {
            return resp([], $e->getMessage(), false);
        }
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
                'firebase_token' => ['required', 'string', 'max:255'],
                'product_id' => ['required', 'numeric'],
                'product_quantity' => ['required', 'numeric'],
            ]);

            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                //Check the user is exist in firebase or not
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if (Member::where('firebase_token', $firebase_token)->doesntExist()) {
                        $firestore = app('firebase.firestore');
                        $database = $firestore->database();
                        $usersFirestore = $database->collection('Users')->documents();

                        // Find the corresponding Firestore document based on the email
                        $userFirestore = null;
                        foreach ($usersFirestore as $document) {
                            $documentName = basename($document->name());

                            // Extract email from the document name
                            $documentEmail = basename($documentName);

                            if ($documentEmail === $user->email) {
                                $userFirestore = $document;
                                break; // Exit the loop after finding the document
                            }
                        }
                        $member = new Member();
                        $member->firebase_token = $user->uid;
                        $member->username = $user->displayName;
                        $member->email = $user->email;
                        if ($userFirestore) {
                            $userData = $userFirestore->data();
                            $member->phone = $userData['mobile_number'];
                            $member->username = $userData['username'];
                        }
                        $member->created_at($user->metadata->createdAt);
                        $member->updated_at($user->metadata->passwordUpdatedAt);
                        $member->save();
                    }

                    $product = Product::find($request->product_id);
                    if ($product == null) {
                        return resp([], "Product Not Found");
                    }

                    $member = Member::where('firebase_token', $firebase_token)->first();
                    $products = Product::find($request->product_id);
                    if ($products->product_status_id == 2) {
                        $productName = $products->name;
                        $messages[] = 'Product ' . $productName . ' Not Available';
                    }
                    if ($products->partner->is_break == true) {
                        $partnerName = $products->partner->name;
                        $messages[] = 'Partner ' . $partnerName . ' Not Active';
                    }
                    if ($products->quantity == 0) {
                        $productName = $products->name;
                        $messages[] = 'Product ' . $productName . ' Sold Out';
                    }
                    if ($products->quantity < $request->product_quantity) {
                        $productName = $products->name;
                        $messages[] = 'Product ' . $productName . ' Not Enough';
                    }
                    if ($products->product_status_id == 2) {
                        $messages[] = "Product " . $products->name . " Is Not Active";
                    }
                    if ($products->trashed()) {
                        $messages[] = "Product " . $products->name . " Is Deleted";
                    }
                    if ($products->partner->is_break == true) {
                        $messages[] = "Product " . $products->name . " Is Not Available. It is because the " . $products->partner->shop_name . " is on break";
                    }
                    $now = Carbon::now();
                    $business_start_time = Carbon::parse($now->format('Y-m-d') . $products->partner->businesshour[0]->start_time);
                    $business_end_time = Carbon::parse($now->format('Y-m-d') . $products->partner->businesshour[0]->end_time);
                    if ($now < $business_start_time || $now > $business_end_time) {
                        $messages[] = "Product " . $products->name . " Is Not Available. It is because the " . $products->partner->shop_name . " is not open";
                    } elseif ($products->partner->resthour[0]->is_break == true) {
                        $rest_start_time = Carbon::parse($now->format('Y-m-d') . $products->partner->resthour[0]->start_time);
                        $rest_end_time = Carbon::parse($now->format('Y-m-d') . $products->partner->resthour[0]->end_time);
                        if ($rest_start_time <= $now && $rest_end_time >= $now) {
                            $messages[] = "Product " . $products->name . " Is Not Available. It is because the " . $products->partner->shop_name . " is on rest";
                        }
                        if ($now->gte($rest_start_time->subMinutes(30))) {
                            $messages[] = "Product " . $products->name . " is not available. It is because the not accept any new order within 30 minutes before the rest time of " . $product->partner->shop_name;
                        }
                    }
                    if ($now->gte($business_end_time->subMinutes(30))) {
                        $messages[] = "Product " . $products->name . " is not available. It is because the not accept any new order within 30 minutes before the Business End time of " . $product->partner->shop_name;
                    }

                    if (isset($messages)) {
                        $messages = implode(', ', $messages);
                        return resp([], $messages, false);
                    }

                    $products = Product::find($request->product_id);
                    $cartItemSame = CartItem::where('product_id', $request->product_id)
                        ->where('member_id', $member->id)
                        ->first();
                    if ($cartItemSame) {
                        $cartItemSame->product_quantity = $cartItemSame->product_quantity + $request->product_quantity;
                        $cartItemSame->update();
                        return resp([], "Cart Item Added successfully");
                    } else {
                        $cartItems = new CartItem();
                        $cartItems->product_id = $request->product_id;
                        $cartItems->product_quantity = $request->product_quantity;
                        $cartItems->member_id = $member->id;
                        $cartItems->save();
                    }

                    return resp([], "Cart Item Added successfully");
                } else {
                    return resp([], "User Not Matched");
                }
            } else {
                return resp([], "Unauthorized");
            }
        } catch (Exception $e) {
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
    public function show(CartItem $cartItem)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(CartItem $cartItem)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, CartItem $cartitem)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $member = $auth->getUser($firebase_token);
                $memberID = Member::where('firebase_token', $firebase_token)->first()->id;
                if ($member != null) {
                    if ($cartitem->member_id == $memberID) {
                        $cartitem->product_quantity = $request->product_quantity;
                        $cartitem->update();
                        return resp([], "Cart Item Updated successfully");
                    } elseif ($cartitem->member_id != $memberID) {
                        return resp([], "Cart Item cannot be deleted because it does not belong to the desired user", false);
                    }
                } else {
                    return resp([], "User Not Matched", false);
                }
            } else {
                return resp([], "Firebase Token is required", false);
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
    public function destroy(Request $request, CartItem $cartitem)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $member = $auth->getUser($firebase_token);
                $memberID = Member::where('firebase_token', $firebase_token)->first()->id;
                if ($member != null) {
                    if ($cartitem->member_id == $memberID) {
                        // Check if the cartitem is soft-deleted
                        if ($cartitem->trashed()) {
                            return resp([], "Cart item already deleted");
                        } else {
                            // Delete cartitem in MySQL using the DELETE method
                            $cartitem->delete();
                            return resp([], "Cart item deleted successfully");
                        }
                    } elseif ($cartitem->member_id != $memberID) {
                        return resp([], "Cart Item cannot be deleted because it does not belong to the desired user", false);
                    }
                } else {
                    return resp([], "User Not Matched", false);
                }
            } else {
                return resp([], "Firebase Token is required", false);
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
}
