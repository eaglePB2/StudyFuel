<?php

namespace App\Http\Controllers\API;

use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use App\Models\Member;

class OrderController extends Controller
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
        // {items: [{name: King Swift, price: 38.37, currency: MYR, tax: 0.00, quantity: 3, image_url: }, {name: Ms. Thalia Schroeder, price: 53.94, currency: MYR, tax: 0.00, quantity: 2, image_url: }]}
        //
        // $item = [
        //     [
        //         "name" => "King Swift",
        //         "price" => "38.37",
        //         "currency" => "MYR",
        //         "tax" => "0.00",
        //         "quantity" => "3",
        //         "image_url" => ""
        //     ],
        //     [
        //         "name" => "Ms. Thalia Schroeder",
        //         "price" => "53.94",
        //         "currency" => "MYR",
        //         "tax" => "0.00",
        //         "quantity" => "2",
        //         "image_url" => ""
        //     ]
        // ];
        // $json_item = json_encode($item);

        // dd($request->all());
        if (!is_array($request->items)) {
            $json_items = $request->items;
        }
        $items = json_decode($json_items, true);

        $member = Member::where('firebase_token', $request->uid)->first();

        $order = new Order();
        $order->member_id = $member->id;
        $order->amount = $request->amount;
        $order->total_price = $request->total_price;
        $order->method_id = $request->method_id;
        $order->save();



        foreach ($items as $item) {
            $order_items = new OrderItem();
            $order_items->order_id = $order->id;
            $order_items->product_id = 1;//我先放一个1进去，因为没有product_id
            $order_items->product_name = $item['name'];
            $order_items->product_price = $item['price'];
            $order_items->product_quantity = $item['quantity'];
            $order_items->save();
        }
        return resp([], "Order created successfully");
    }

    /**
     * Display the specified resource.
     */
    public function show(Order $order)
    {
        //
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
