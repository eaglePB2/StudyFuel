<?php

namespace App\Http\Controllers\Checkout;

use App\Http\Controllers\Controller;
use App\Http\Requests\Checkout\CartRequest;
use App\Services\CheckoutQuoter;
use Illuminate\Http\JsonResponse;

class CheckoutController extends Controller
{
    /** Prices a cart. Problems are data (200 with `can_order` false), never errors. Writes nothing. */
    public function quote(CartRequest $request, CheckoutQuoter $quoter): JsonResponse
    {
        return response()->json(['data' => $quoter->quote($request->integer('merchant_id'), $request->cartItems())]);
    }
}
