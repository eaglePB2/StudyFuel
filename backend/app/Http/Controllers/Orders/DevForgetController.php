<?php

namespace App\Http\Controllers\Orders;

use App\Enums\ApiError;
use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Http\JsonResponse;

/** Dev-only: deletes an order with its lines, payments and ratings, so an integration test leaves no data behind. Routed only in local/testing. */
class DevForgetController extends Controller
{
    public function __invoke(string $code): JsonResponse
    {
        $deleted = Order::where('code', $code)->delete(); // lines, payments and ratings cascade

        return $deleted ? response()->json(['data' => ['code' => $code]]) : ApiError::NotFound->response();
    }
}
