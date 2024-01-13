<?php

namespace App\Http\Controllers;

use App\Models\Order;
use Illuminate\Support\Arr;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Support\Facades\Validator;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class OrderController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $orders = Order::with('member', 'payment_method','order_items','order_status')->get();
        return view('admin.orders.index', compact('orders'));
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
    public function show(Order $order)
    {
        //
        return view('admin.orders.view', compact('order'));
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
        // try {

        //     $requestData = $request->all();

        //     $originalData = $order->toArray();

        //     if ($requestData == $originalData) {
        //         return response()->json(['success' => 'No changes made.']);
        //     }

        //     $validatedData = $request->validate([
        //         'member_id' => ['required', 'exists:members,id'],
        //         'quantity' => ['required', 'integer'],
        //         'total_price' => ['required', 'numeric', 'min:0'],
        //         'method_id' => ['required', 'exists:payment_methods,id'],
        //         'status' => ['boolean'],
        //         'payment_id' => ['nullable', 'string'],
        //     ]);

        //     if ($request->ajax()) {
        //         // Update Order in MySQL
        //         $order->member_id = $validatedData['member_id'];
        //         $order->quantity = $validatedData['quantity'];
        //         $order->total_price = $validatedData['total_price'];
        //         $order->method_id = $validatedData['method_id'];
        //         $order->status = $validatedData['status'] ?? false;
        //         $order->payment_id = $validatedData['payment_id'];

        //         // Save order
        //         $order->update();

        //         return response()->json(['success' => 'Partner Updated successfully.']);
        //     }
        // } catch (\Exception $e) {
        //     // Check if it's a ValidationException (form validation errors)
        //     if ($e instanceof ValidationException) {
        //         $errorMessages = $e->validator->errors()->all();
        //     } else {
        //         $errorMessages[] = $e->getMessage();
        //     }
        //     return response()->json(['errors' => $errorMessages], 500);
        // }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Order $order)
    {
        //
        // try {
        //     $order->delete();
        //     return response()->json(['success' => 'Order Deleted successfully.']);
        // } catch (\Exception $e) {
        //     return response()->json(['errors' => $e->getMessage()], 500);
        // }
    }
}
