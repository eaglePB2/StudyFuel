<?php

namespace App\Http\Controllers\Orders;

use App\Enums\ApiError;
use App\Enums\OrderStatus;
use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use LogicException;

/** Dev-only HTTP twin of `orders:dev-advance` (docs/api/orders-v1.md). Routed only in local/testing. */
class DevAdvanceController extends Controller
{
    public function __invoke(Request $request, string $code): JsonResponse
    {
        $status = $request->input('status');
        $to = is_string($status) ? OrderStatus::tryFrom($status) : null; // an array must 422, not 500

        try {
            $order = Order::advanceByCode($code, $to);
        } catch (ModelNotFoundException) {
            return ApiError::NotFound->response();
        } catch (LogicException) {
            return ApiError::InvalidTransition->response();
        }

        return response()->json(['data' => ['code' => $order->code, 'status' => $order->status->value]]);
    }
}
