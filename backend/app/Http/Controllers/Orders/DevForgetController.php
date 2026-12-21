<?php

namespace App\Http\Controllers\Orders;

use App\Enums\ApiError;
use App\Http\Controllers\Controller;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Order;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

/** Dev-only: deletes an order with its lines, payments and ratings, so an integration test leaves no data behind. Routed only in local/testing. */
class DevForgetController extends Controller
{
    public function __invoke(string $code): JsonResponse
    {
        $order = Order::where('code', $code)->first();
        if (! $order) {
            return ApiError::NotFound->response();
        }

        DB::transaction(function () use ($order) {
            $foodIds = FoodRating::whereIn('order_item_id', $order->items()->select('id'))->pluck('food_id')->unique();
            $order->delete(); // lines, payments and ratings cascade
            Food::withTrashed()->whereIn('id', $foodIds)->get()->each->refreshRating(); // the cached average and count must not keep the deleted ratings
        });

        return response()->json(['data' => ['code' => $code]]);
    }
}
