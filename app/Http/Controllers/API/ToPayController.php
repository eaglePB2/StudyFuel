<?php

namespace App\Http\Controllers\API;

use Carbon\Carbon;
use App\Models\ToPay;
use App\Models\Member;
use App\Models\Product;
use App\Models\CartItem;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class ToPayController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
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
    public function store(Request $request, ToPay $toPay)
    {
        //
        try {
            $request->validate([
                'firebase_token' => ['required', 'string', 'max:255'],
                'product' => ['required', 'array'],
                'product.*.product_id' => ['required', 'integer'],
                'product.*.product_quantity' => ['required', 'integer'],
                'product.*.cart_item_id' => ['required', 'integer']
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
                            $member->bio = $userData['bio'] ?? "This user is lazy, didn't leave any bio...";
                        }
                        $member->created_at($user->metadata->createdAt);
                        $member->updated_at($user->metadata->passwordUpdatedAt);
                        $member->save();
                    }

                    if ($request->product == null) {
                        return resp([], "Product Not Found");
                    }

                    $member = Member::where('firebase_token', $firebase_token)->first();
                    $productsToPurchase = $request->product;
                    foreach ($productsToPurchase as $product) {
                        $products = Product::find($product['product_id']);
                        if ($products == null) {
                            $productNull = $product['product_name'];
                            $messages[] = 'Product ' . $productNull . ' Not Found';
                        }
                        if ($products->product_status_id == 2) {
                            $productName = $products->name;
                            $messages[] = 'Product ' . $productName . ' Not Available';
                        }
                        if ($products->partner->is_break == true) {
                            $partnerName = $products['partner']->name;
                            $messages[] = 'Partner' . $partnerName . 'Not Active';
                        }
                        if ($products->quantity == 0) {
                            $productName = $products->name;
                            $messages[] = 'Product ' . $productName . ' Sold Out';
                        }
                        if ($products->quantity < $product['product_quantity']) {
                            $productName = $products->name;
                            $messages[] = 'Product ' . $productName . ' Not Enough';
                        }
                        if ($products->product_status_id == 2) {
                            $messages[] = "Product " . $products->name . " Is Not Active";
                        } elseif ($products->trashed()) {
                            $messages[] = "Product " . $products->name . " Is Deleted";
                        } elseif ($products->partner->is_break == true) {
                            $messages[] = "Product " . $products->name . " Is Not Available. It is because the" . $products->partner->partner_name . "is on break";
                        }
                        $now = Carbon::now();
                        $business_start_time = Carbon::parse($now->format('Y-m-d') . $products->partner->businesshour[0]->start_time);
                        $business_end_time = Carbon::parse($now->format('Y-m-d') . $products->partner->businesshour[0]->end_time);
                        if ($now < $business_start_time || $now > $business_end_time) {
                            $messages[] = "Product " . $product->name . " Is Not Available. It is because the " . $product->partner->partner_name . "is not open";
                            // Check if current time is within 30 minutes before the End time of business hour

                        } elseif ($products->partner->resthour[0]->is_break == true) {
                            $rest_start_time = Carbon::parse($now->format('Y-m-d') . $products->partner->resthour[0]->start_time);
                            $rest_end_time = Carbon::parse($now->format('Y-m-d') . $products->partner->resthour[0]->end_time);
                            if ($rest_start_time <= $now && $rest_end_time >= $now) {
                                $messages[] = "Product " . $product->name . " Is Not Available. It is because the " . $product->partner->partner_name . "is on rest";
                            }
                            // Check if current time is within 30 minutes before the start time of rest hour
                            if ($now->gte($rest_start_time->subMinutes(30))) {
                                $messages[] = "Product " . $products->name . " is not available. It is because the not accept any new order within 30 minutes before the rest time of " . $product->partner->partner_name . ".";
                            }
                        }
                        if ($now->gte($business_end_time->subMinutes(30))) {
                            $messages[] = "Product " . $products->name . " is not available. It is because the not accept any new order within 30 minutes before the Business End time of " . $product->partner->partner_name . ".";
                        }
                    }
                    if (isset($messages)) {
                        $messages = implode(', ', $messages);
                        return resp([], $messages, false);
                    }

                    $productsToPurchase = $request->product;
                    foreach ($productsToPurchase as $product) {
                        $products = Product::find($product['product_id']);
                        $products->quantity = $products->quantity - $product['product_quantity'];
                        $products->update();
                        $toPay = new ToPay();
                        $toPay->member_id = $member->id;
                        $toPay->product_id = $product['product_id'];
                        $toPay->product_name = $toPay->products->name;
                        $toPay->product_price = $toPay->products->price;
                        $toPay->product_quantity = $product['product_quantity'];
                        $toPay->save();

                        $cartItem = CartItem::find($product['cart_item_id']);
                        $cartItem->delete();
                    }

                    return resp([], "To Pay created successfully");
                } else {
                    return resp([], "User Not Matched");
                }
            } else {
                return resp([], "Unauthorized");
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
    public function show(ToPay $toPay)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(ToPay $toPay)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, ToPay $toPay)
    {
        //
        try {
            $request->validate([
                'firebase_token' => ['required', 'string', 'max:255'],
                'product' => ['required', 'array'],
                'product.*.product_id' => ['required', 'integer'],
                'product.*.product_quantity' => ['required', 'integer']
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
                            $member->bio = $userData['bio'] ?? "This user is lazy, didn't leave any bio...";
                        }
                        $member->created_at($user->metadata->createdAt);
                        $member->updated_at($user->metadata->passwordUpdatedAt);
                        $member->save();
                    }

                    $member = Member::where('firebase_token', $firebase_token)->first();
                    $productsToPurchase = $request->product;
                    foreach ($productsToPurchase as $product) {
                        $products = Product::find($product['product_id']);

                        $topay = ToPay::where('member_id', $member->id)->where('product_id', $product['product_id'])->where('is_paid', false)->where('status', null)->first();
                        if ($topay) {
                            $products->quantity += $topay->product_quantity;
                            $products->update();

                            $topay->status = false;
                            $topay->update();
                        }
                    }
                    if ($topay == null) {
                        return resp([], "To Pay Not Found");
                    }

                    return resp([], "To Pay Cancell Or Fail successfully");
                } else {
                    return resp([], "User Not Matched");
                }
            } else {
                return resp([], "Unauthorized");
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
    public function destroy(ToPay $toPay)
    {
        //
    }
}
