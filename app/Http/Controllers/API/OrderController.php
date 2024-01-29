<?php

namespace App\Http\Controllers\API;

use Carbon\Carbon;
use App\Models\Order;
use App\Models\ToPay;
use App\Models\Member;
use App\Models\Method;
use App\Models\Partner;
use App\Models\Product;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class OrderController extends Controller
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
                            $member->bio = $userData['bio'] ?? "This user is lazy, didn't leave any bio...";
                        }
                        $member->created_at($user->metadata->createdAt);
                        $member->updated_at($user->metadata->passwordUpdatedAt);
                        $member->save();
                    }

                    //Action
                    $member = Member::where('firebase_token', $firebase_token)->first();
                    $orders = Order::where('member_id', $member->id)
                        ->select('id', 'quantity', 'total_price', 'method_id', 'payment_id', 'order_status_id', 'created_at')
                        ->with(["order_status"])
                        ->get()->toArray();
                    return resp($orders, "Successfully");
                } else {
                    return resp([], "User Not Matched", false);
                }
            }
            return resp([], "Unauthorized", false);
        } catch (\Exception $e) {
            return resp([], $e->getMessage(), false);
        }
    }

    public function getIndexForPartner(Request $request)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                //Check the partner is exist in firebase or not
                $firebasepartner = $auth->getUser($firebase_token);
                $partner = Partner::where('firebase_token', $firebase_token)->first();
                if ($firebasepartner->uid == $partner->firebase_token) {
                    //Action
                    $order_items = Orderitem::whereHas('products', function ($query) use ($partner) {
                        $query->where('partner_id', $partner->id);
                    })->select('id', 'order_id', 'product_id', 'product_quantity', 'product_price', 'order_status_id', 'created_at')
                        ->with(['products', 'order', 'order_status'])
                        ->get()
                        ->toArray();


                    return resp($order_items, "Successfully");
                } else {
                    return resp([], "User Not Matched", false);
                }
            }
            return resp([], "Unauthorized", false);
        } catch (\Exception $e) {
            // return resp([], $e->getMessage(), false);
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
        // 看这个
        try {
            if ($request->payment_method == 'ewallet') {
                $request->validate([
                    'firebase_token' => 'required',
                    'items' => 'required',
                    'total' => 'required',
                    'id' => 'required',
                    'payment_method' => 'required',
                ]);
                $firebase_token = $request->firebase_token;
            } elseif ($request->data['payer']['payment_method'] == 'paypal') {
                $firebase_token = $request->data['firebase_token'];
            }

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

                    if ($request->data != null) {
                        $method = 'paypal';
                    } elseif ($request->payment_method == 'ewallet') {
                        $method = 'ewallet';
                    } else {
                        return resp([], "Payment Method Not Matched", false);
                    }

                    //Check the payment method
                    if ($method == 'paypal') {
                        //To read the data in the third level of the Json file
                        $items = $request->data['transactions'][0]['item_list']['items'];
                        foreach ($items as $item) {
                            $product = Product::where('id', $item['sku'])->withTrashed()->first();
                            if ($product == null) {
                                $messages[] = "Product " . $item['name'] . " Not Exist";
                            } elseif ($product->quantity < $item['quantity']) {
                                $messages[] = "Product " . $product->name . " Quantity Not Enough";
                            } elseif ($product->product_status_id == 2) {
                                $messages[] = "Product " . $product->name . " Is Not Active";
                            } elseif ($product->trashed()) {
                                $messages[] = "Product " . $product->name . " Is Deleted";
                            } elseif ($product->partner->is_break == true) {
                                $messages[] = "Product " . $product->name . " Is Not Available. It is because the" . $product->partner->shop_name . "is on break";
                            }
                            $now = Carbon::now();
                            $business_start_time = Carbon::parse($now->format('Y-m-d') . $product->partner->businesshour[0]->start_time);
                            $business_end_time = Carbon::parse($now->format('Y-m-d') . $product->partner->businesshour[0]->end_time);
                            if ($now < $business_start_time || $now > $business_end_time) {
                                $messages[] = "Product " . $product->name . " Is Not Available. It is because the " . $product->partner->shop_name . "is not open";
                            } elseif ($product->partner->resthour[0]->is_break == true) {
                                $rest_start_time = Carbon::parse($now->format('Y-m-d') . $product->partner->resthour[0]->start_time);
                                $rest_end_time = Carbon::parse($now->format('Y-m-d') . $product->partner->resthour[0]->end_time);
                                if ($rest_start_time <= $now && $rest_end_time >= $now) {
                                    $messages[] = "Product " . $product->name . " Is Not Available. It is because the " . $product->partner->shop_name . "is on rest";
                                }
                                // Check if current time is within 30 minutes before the start time of rest hour
                                if ($now->gte($rest_start_time->subMinutes(30))) {
                                    $messages[] = "Product " . $product->name . " is not available. It is because the not accept any new order within 30 minutes before the rest time of " . $product->partner->shop_name;
                                }
                            }
                            if ($now->gte($business_end_time->subMinutes(30))) {
                                $messages[] = "Product " . $product->name . " is not available. It is because the not accept any new order within 30 minutes before the Business End time of " . $product->partner->shop_name;
                            }
                        }
                        if (isset($messages)) {
                            $messages = implode(', ', $messages);
                            return resp([], $messages, false);
                        }

                        //To read the data in the Second level of the Json file
                        $getmethodid = $request->data['payer']['payment_method'];

                        $member = Member::where('firebase_token', $firebase_token)->first();
                        $method = Method::where('name', ucfirst($getmethodid))->first();

                        $order = new Order();
                        $order->member_id = $member->id;

                        //An method to convert the Json file to array
                        // if (!is_array($items)) {
                        //     $json_items = $items;
                        //     $items = json_decode($json_items, true);
                        // }

                        // $messaging = app('firebase.messaging');
                        // $message = CloudMessage::withTarget('token', $order->member->firebase_token)
                        //     ->withNotification(Notification::create($order->member->username.' Your Order '.$order->id.' is completed', 'Please go to the shop and take away your food.' ));
                        //     // ->withData(['key' => 'value']);

                        // $messaging->send($message);

                        foreach ($items as $item) {
                            $order->quantity += $item['quantity'];
                        }
                        $order->total_price = $request->data['transactions'][0]['amount']['total'];
                        $order->method_id = $method->id;
                        $order->payment_id = $request->data['id'];
                        $order->save();

                        foreach ($items as $item) {
                            $order_items = new OrderItem();
                            $order_items->order_id = $order->id;
                            $order_items->product_id = $item['sku'];
                            $order_items->product_name = $order_items->products->name;
                            $order_items->product_price = $order_items->products->price;
                            $order_items->product_quantity = $item['quantity'];

                            $product = Product::where('id', $item['sku'])->first();
                            // $product->quantity -= $item['quantity'];

                            $topay = ToPay::where('product_id', $item['sku'])
                                ->where('member_id', $member->id)
                                ->where('status', null)
                                ->where('is_paid', false)
                                ->where('created_at', '>=', Carbon::now()->subMinutes(5))
                                ->first();
                            if ($topay != null) {
                                $topay->is_paid = true;
                                $topay->status = true;
                                $topay->save();
                            }
                            $order_items->partner_id = $product->partner_id;
                            $order_items->save();

                            $product->save();
                        }
                        return resp([], "Order created successfully");
                    } elseif ($method == 'ewallet') {
                        $items = $request->items;
                        foreach ($items as $item) {
                            $product = Product::where('id', $item['sku'])->withTrashed()->first();
                            if ($product == null) {
                                $messages[] = "Product " . $item['name'] . " Not Exist";
                            } elseif ($product->quantity < $item['quantity']) {
                                $messages[] = "Product " . $product->name . " Quantity Not Enough";
                            } elseif ($product->product_status_id == 2) {
                                $messages[] = "Product " . $product->name . " Is Not Active";
                            } elseif ($product->trashed()) {
                                $messages[] = "Product " . $product->name . " Is Deleted";
                            } elseif ($product->partner->is_break == true) {
                                $messages[] = "Product " . $product->name . " Is Not Available. It is because the" . $product->partner->shop_name . "is on break";
                            }
                            $now = Carbon::now();
                            $business_start_time = Carbon::parse($now->format('Y-m-d') . $product->partner->businesshour[0]->start_time);
                            $business_end_time = Carbon::parse($now->format('Y-m-d') . $product->partner->businesshour[0]->end_time);
                            if ($now < $business_start_time || $now > $business_end_time) {
                                $messages[] = "Product " . $product->name . " Is Not Available. It is because the " . $product->partner->shop_name . "is not open";
                            } elseif ($product->partner->resthour[0]->is_break == true) {
                                $rest_start_time = Carbon::parse($now->format('Y-m-d') . $product->partner->resthour[0]->start_time);
                                $rest_end_time = Carbon::parse($now->format('Y-m-d') . $product->partner->resthour[0]->end_time);
                                if ($rest_start_time <= $now && $rest_end_time >= $now) {
                                    $messages[] = "Product " . $product->name . " Is Not Available. It is because the " . $product->partner->shop_name . "is on rest";
                                }
                                // Check if current time is within 30 minutes before the start time of rest hour
                                if ($now->gte($rest_start_time->subMinutes(30))) {
                                    $messages[] = "Product " . $product->name . " is not available. It is because the not accept any new order within 30 minutes before the rest time of " . $product->partner->shop_name;
                                }
                            }
                            if ($now->gte($business_end_time->subMinutes(30))) {
                                $messages[] = "Product " . $product->name . " is not available. It is because the not accept any new order within 30 minutes before the Business End time of " . $product->partner->shop_name;
                            }
                        }
                        if (isset($messages)) {
                            $messages = implode(', ', $messages);
                            return resp([], $messages, false);
                        }
                        //To read the data in the Second level of the Json file
                        $getmethodid = $request->payment_method;

                        $member = Member::where('firebase_token', $firebase_token)->first();
                        $method = Method::where('name', ucfirst($getmethodid))->first();

                        $order = new Order();
                        $order->member_id = $member->id;

                        foreach ($items as $item) {
                            $order->quantity += $item['quantity'];
                        }
                        $order->total_price = $request->total;
                        $order->method_id = $method->id;
                        $order->payment_id = $request->id;
                        $order->save();

                        foreach ($items as $item) {
                            $order_items = new OrderItem();
                            $order_items->order_id = $order->id;
                            $order_items->product_id = $item['sku'];
                            $order_items->product_name = $order_items->products->name;
                            $order_items->product_price = $order_items->products->price;
                            $order_items->product_quantity = $item['quantity'];

                            $product = Product::where('id', $item['sku'])->first();
                            $order_items->partner_id = $product->partner_id;
                            $order_items->save();

                            $product->save();
                        }

                        // $auth = Firebase::project('studyfuel')->auth();
                        // //Check the user is exist in firebase or not
                        // $user = $auth->getUser($firebase_token);
                        // $firestore = app('firebase.firestore');
                        // $database = $firestore->database();
                        // $usersFirestore = $database->collection('Users')->documents();

                        // // Find the corresponding Firestore document based on the email
                        // $userFirestore = null;
                        // foreach ($usersFirestore as $document) {
                        //     $documentName = basename($document->name());

                        //     // Extract email from the document name
                        //     $documentEmail = basename($documentName);

                        //     if ($documentEmail === $user->email) {
                        //         $userFirestore = $document;
                        //         break; // Exit the loop after finding the document
                        //     }
                        // }

                        // $member = Member::where('firebase_token', $firebase_token)->first();
                        // if ($userFirestore) {
                        //     $member->ewallet = $userFirestore->data()['ewallet'];
                        // }


                        // $messaging = app('firebase.messaging');

                        // $message = CloudMessage::withTarget('token', $order->member->firebase_token)
                        //     ->withNotification(Notification::create($order->member->username . ' Your Order ' . $order->id . ' is completed', 'Please go to the shop and take away your food.'));

                        return resp([], "Order created successfully");
                    }
                } else {
                    return resp([], "User Not Matched", false);
                }
            } else {
                return resp([], "Unauthorized", false);
            }
        } catch (\Exception $e) {
            // return resp([], $e->getMessage(), false);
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
    public function show(Request $request, Order $order)
    {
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

                    $orders = Order::where('member_id', $member->id)->where('id', $order->id)->with(["order_items", "order_status"])->get()->all();
                    return resp($orders, "Successfully");
                } else {
                    return resp([], "User Not Matched", false);
                }
            }
            throw new \Exception("Unauthorized", false);
        } catch (\Exception $e) {
            // return resp([], $e->getMessage(), false);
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
     * Show the form for editing the specified resource.
     */
    public function edit(Order $order)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, OrderItem $orderitem)
    {
        //
        try {
            $request->validate([
                'order_status_id' => 'required',
            ]);
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                //Check the partner is exist in firebase or not
                $partnerFirebase = $auth->getUser($firebase_token);
                if ($partnerFirebase != null) {
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    $orderitem = OrderItem::where('id', $orderitem->id)->first();
                    if ($partner->id == $orderitem->products->partner_id) {
                        $orderitem->order_status_id = $request->order_status_id;
                        $orderitem->update();
                        // Check if all order items under the order have the desired order status
                        $allItemsProcessed = OrderItem::where('order_id', $orderitem->order_id)
                            ->where('order_status_id', $request->order_status_id)
                            ->count() == OrderItem::where('order_id', $orderitem->order_id)->count();

                        if ($allItemsProcessed) {
                            // Update the order status
                            $order = Order::where('id', $orderitem->order_id)->first();
                            $order->order_status_id = $request->order_status_id;
                            $order->update();
                        }


                        $allPartnerItemsCompleted = OrderItem::where('order_id', $orderitem->order_id)
                            ->where('order_status_id', 4)
                            ->where('partner_id', $partner->id)
                            ->count() == OrderItem::where('order_id', $orderitem->order_id)->where('partner_id', $partner->id)->count();
                        if ($allPartnerItemsCompleted) {
                            // Update the order status
                            $orderCompleted = OrderItem::where('order_id', $orderitem->order_id)->where('order_status_id', 4)
                                ->where('partner_id', $partner->id)->get()->all();
                            foreach ($orderCompleted as $item) {
                                $item->order_status_id = 5;
                                $item->update();
                            }
                        }

                        $orderitem = OrderItem::where('id', $orderitem->id)->first();
                        $allItemsCompleted = OrderItem::where('order_id', $orderitem->order_id)
                            ->where('order_status_id', 5)
                            ->count() == OrderItem::where('order_id', $orderitem->order_id)->count();
                        if ($allItemsCompleted) {
                            $order = Order::where('id', $orderitem->order_id)->first();
                            $order->order_status_id = 5;

                            // $messaging = app('firebase.messaging');
                            // $message = CloudMessage::withTarget('token', $order->member->firebase_token)
                            //     ->withNotification(Notification::create($order->member->username.' Your Order '.$order->id.' is completed', 'Please go to the shop and take away your food.' ));
                            //     // ->withData(['key' => 'value']);

                            // $messaging->send($message);

                            $order->update();
                        }
                    } else {
                        return resp([], "Partner Not Matched", false);
                    }

                    return resp([], "Order Item updated successfully");
                } else {
                    return resp([], "Partne Not Exist", false);
                }
            }
            throw new \Exception("Unauthorized");
        } catch (\Exception $e) {
            // return resp([], $e->getMessage(), false);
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
     * Update the specified resource in storage.
     */
    public function updateQR(Request $request)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                //Check the user is exist in firebase or not
                $user = $auth->getUser($firebase_token);
                $member = Member::where('firebase_token', $firebase_token)->first();
                if ($user->uid == $member->firebase_token) {
                    $partner = Partner::where('random_code', $request->random_code)->first();
                    if ($partner != null) {

                        $PendingToReceiveditem = OrderItem::where('partner_id', $partner->id)
                            ->where('order_status_id', 5)
                            ->whereHas('order', function ($query) use ($member) {
                                $query->where('member_id', $member->id);
                            })
                            ->get()->all();

                        if ($PendingToReceiveditem == null) {
                            return resp([], "Your Pending To Received Order Not Found", false);
                        }

                        foreach ($PendingToReceiveditem as $item) {

                            $item->order_status_id = 6;
                            $item->update();

                            // Check if all order items under the order have the desired order status
                            $allItemsProcessed = OrderItem::where('order_id', $item->order_id)
                                ->where('order_status_id', 6)
                                ->count() == OrderItem::where('order_id', $item->order_id)->count();

                            if ($allItemsProcessed) {
                                // Update the order status
                                $order = Order::where('id', $item->order_id)->first();
                                $order->order_status_id = 6;
                                $order->update();
                            }
                        }
                    } else {
                        return resp([], "QR Code Not Available", false);
                    }

                    return resp([], "Order Item updated successfully");
                } else {
                    return resp([], "Partne Not Exist", false);
                }
            }
            throw new \Exception("Unauthorized", false);
        } catch (\Exception $e) {
            // return resp([], $e->getMessage(), false);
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
    public function destroy(Order $order)
    {
        //
    }
}
