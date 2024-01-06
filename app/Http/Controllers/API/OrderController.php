<?php

namespace App\Http\Controllers\API;

use App\Models\Order;
use App\Models\Member;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use App\Models\Method;
use App\Models\Partner;
use Kreait\Laravel\Firebase\Facades\Firebase;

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
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if (Member::where('firebase_token', $firebase_token)->doesntExist()) {
                        $member = new Member();
                        $member->firebase_token = $user->uid;
                        $member->username = $user->displayName;
                        $member->email = $user->email;
                        $member->phone = $user->phoneNumber;
                        $member->photo_url = $user->photoUrl;
                        $member->created($user->metadata->createdAt);
                        $member->updated($user->metadata->passwordUpdatedAt);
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
                    return resp([], "User Not Matched");
                }
            }
            return resp([], "Unauthorized");
        } catch (\Exception $e) {
            return resp([], $e->getMessage(), false);
        }
    }

    // public function getIndexForPartner(Request $request){
    //      //
    //     try {
    //         $firebase_token = $request->firebase_token;
    //         if ($firebase_token != null) {
    //             $auth = Firebase::project('Merchantfuel')->auth();
    //             $partner = $auth->getUser($firebase_token);
    //             if ($partner != null) {
    //                 //Action
    //                 $partner = Partner::where('firebase_token', $firebase_token)->first();
    //                 $orders = Orderitem::where('member_id', $partner->id)
    //                     ->select('id', 'quantity', 'total_price', 'method_id', 'payment_id', 'order_status_id', 'created_at')
    //                     ->with(["order_status"])
    //                     ->get()->toArray();
    //                 return resp($orders, "Successfully");
    //             } else {
    //                 return resp([], "User Not Matched");
    //             }
    //         }
    //         return resp([], "Unauthorized");
    //     } catch (\Exception $e) {
    //         return resp([], $e->getMessage(), false);
    //     }
    // }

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
        // return resp($request->data['firebase_token'], "firebase_token");
        try {
            $firebase_token = $request->data['firebase_token'];
            if ($firebase_token != null) {
                $auth = Firebase::project('studyfuel')->auth();
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if (Member::where('firebase_token', $firebase_token)->doesntExist()) {
                        $member = new Member();
                        $member->firebase_token = $user->uid;
                        $member->username = $user->displayName;
                        $member->email = $user->email;
                        $member->phone = $user->phoneNumber;
                        $member->photo_url = $user->photoUrl;
                        $member->created($user->metadata->createdAt);
                        $member->updated($user->metadata->passwordUpdatedAt);
                        $member->save();
                    }

                    //Check the payment method
                    if ($request->data['payer']['payment_method'] == 'paypal') {
                        //To read the data in the Second level of the Json file
                        $getmethodid = $request->data['payer']['payment_method'];

                        $member = Member::where('firebase_token', $firebase_token)->first();
                        $method = Method::where('name', ucfirst($getmethodid))->first();

                        $order = new Order();
                        $order->member_id = $member->id;

                        //To read the data in the third level of the Json file
                        $items = $request->data['transactions'][0]['item_list']['items'];

                        //An method to convert the Json file to array
                        // if (!is_array($items)) {
                        //     $json_items = $items;
                        //     $items = json_decode($json_items, true);
                        // }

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
                            $order_items->product_name = $item['name'];
                            $order_items->product_price = $item['price'];
                            $order_items->product_quantity = $item['quantity'];
                            $order_items->save();
                        }
                        return resp([], "Order created successfully");
                    }
                } else {
                    return resp([], "User Not Matched");
                }
            } else {
                return resp([], "Unauthorized");
            }
        } catch (\Exception $e) {
            return resp([], $e->getMessage(), false);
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
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if (Member::where('firebase_token', $firebase_token)->doesntExist()) {
                        $member = new Member();
                        $member->firebase_token = $user->uid;
                        $member->username = $user->displayName;
                        $member->email = $user->email;
                        $member->phone = $user->phoneNumber;
                        $member->photo_url = $user->photoUrl;
                        $member->created($user->metadata->createdAt);
                        $member->updated($user->metadata->passwordUpdatedAt);
                        $member->save();
                    }
                    $member = Member::where('firebase_token', $firebase_token)->first();

                    $orders = Order::where('member_id', $member->id)->where('id', $order->id)->with(["order_items", "order_status"])->get()->all();
                    return resp($orders, "Successfully");
                } else {
                    return resp([], "User Not Matched");
                }
            }
            throw new \Exception("Unauthorized");
        } catch (\Exception $e) {
            return resp([], $e->getMessage(), false);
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
    public function update(Request $request, Order $order)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Order $order)
    {
        //
    }
}
