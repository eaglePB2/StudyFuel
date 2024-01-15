<?php

namespace App\Http\Controllers;

use App\Models\ToPay;
use App\Models\Member;
use App\Models\Product;
use App\Models\CartItem;
use Illuminate\Http\Request;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class CartItemController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $cartItems = CartItem::all()->toArray();
        return resp($cartItems,'success');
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
                            $partnerName = $products->partner->name;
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
                    }
                    if (isset($messages)) {
                        $messages = implode(', ', $messages);
                        return resp([], $messages, false);
                    }

                    foreach ($productsToPurchase as $product) {
                        $products = Product::find($product['product_id']);
                        $cartItems = new CartItem();
                        $cartItems->product_id = $product['product_id'];
                        $cartItems->product_name = $products->name;
                        $cartItems->product_price = $products->price;
                        $cartItems->product_quantity = $product['product_quantity'];
                        $cartItems->member_id = $member->id;
                        $cartItems->save();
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
    public function update(Request $request, CartItem $cartItem)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Request $request,CartItem $cartItem)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $member = $auth->getUser($firebase_token);
                $memberID = Member::where('firebase_token', $firebase_token)->first()->id;
                $cartItem = CartItem::find($cartItem->id);
                if ($member != null) {
                    if ($cartItem->member_id == $memberID) {
                        // Check if the cartItem is soft-deleted
                        if ($cartItem->trashed()) {
                            return resp([], "cartItem already deleted");
                        } else {
                            $topay = ToPay::where('cartItem_id', $cartItem->id)->where('is_paid', false)->where('status', null)->get();
                            if ($topay != null) {
                                $messages = "cartItem cant be deleted because it has been on hold to pay by customer";
                                return resp([], $messages , false);
                            }
                            // Delete cartItem in MySQL using the DELETE method
                            $cartItem->delete();
                            return resp([], "cartItem deleted successfully");
                        }
                    } elseif ($cartItem->member_id != $memberID) {
                        return resp([], "Cart Item cannot be deleted because it does not belong to the desired user", false);
                    }
                } else {
                    return resp([], "Partner Not Matched", false);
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
