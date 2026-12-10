<?php

namespace App\Http\Controllers\Checkout;

use App\Enums\ApiError;
use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Checkout\CartRequest;
use App\Http\Requests\Orders\OrderIndexRequest;
use App\Http\Resources\OrderResource;
use App\Http\Resources\OrderSummaryResource;
use App\Models\Food;
use App\Models\Order;
use App\Payments\PaymentGateway;
use App\Payments\PaymentUrls;
use App\Services\CheckoutQuoter;
use App\Support\OrderCode;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\DB;

/**
 * docs/api/checkout-v1.md. Money-moving steps return their error responses (instead of throwing) so that a
 * status change made on the way, e.g. `expired` or `failed`, is committed with the transaction.
 */
class OrderController extends Controller
{
    public function store(CartRequest $request, CheckoutQuoter $quoter, PaymentGateway $gateway): JsonResponse
    {
        $user = $request->user();

        // One transaction: a gateway failure (PaymentGatewayException, 502) rolls back everything, including
        // the cancelling of the student's other pending orders.
        return DB::transaction(function () use ($request, $quoter, $gateway, $user) {
            $quote = $quoter->quote($request->integer('merchant_id'), $request->cartItems());
            if (! $quote['can_order']) {
                return ApiError::CartInvalid->response(['quote' => $quote]);
            }

            $pending = Order::query()->where('user_id', $user->id)->where('status', OrderStatus::PendingPayment);
            (clone $pending)->where('expires_at', '<=', now())->update(['status' => OrderStatus::Expired]);
            $pending->update(['status' => OrderStatus::Cancelled]);

            $order = Order::query()->create([
                'code' => OrderCode::unique(),
                'user_id' => $user->id,
                'merchant_id' => $quote['merchant']['id'],
                'status' => OrderStatus::PendingPayment,
                'total_sen' => $quote['total_sen'],
                'expires_at' => now()->addMinutes(config('studyfuel.order_ttl_minutes')),
            ]);
            // Name and price are copied: later menu edits never change an old order.
            $order->items()->createMany(array_map(
                fn (array $l) => array_intersect_key($l, array_flip(['food_id', 'name', 'unit_price_sen', 'quantity', 'line_total_sen'])),
                $quote['lines'],
            ));

            $created = $gateway->createOrder($order);
            $order->payment()->create([
                'driver' => config('services.payment_driver'),
                'provider_order_id' => $created->providerOrderId,
                'status' => PaymentStatus::Created,
                'amount_sen' => $order->total_sen,
                'payload' => $created->payload,
            ]);

            return response()->json([
                'data' => (new OrderResource($order->load('merchant:id,name', 'items.rating')))->resolve(),
                'payment' => [
                    'approve_url' => $created->approveUrl,
                    'return_url' => PaymentUrls::return($order),
                    'cancel_url' => PaymentUrls::cancel($order),
                ],
            ], 201);
        });
    }

    /** The student's paid orders: `active` (oldest first: what to collect next) or `history` (newest collected first). */
    public function index(OrderIndexRequest $request): AnonymousResourceCollection
    {
        $orders = Order::query()->where('user_id', $request->user()->id)->with('merchant:id,name', 'items');

        $orders = $request->validated('scope') === 'active'
            ? $orders->whereIn('status', OrderStatus::active())->orderBy('paid_at')->orderBy('id')
            : $orders->whereIn('status', [OrderStatus::Collected, OrderStatus::Refunded])->orderByRaw('coalesce(refunded_at, collected_at) desc')->orderByDesc('id');

        return OrderSummaryResource::collection($orders->paginate(15)->withQueryString());
    }

    public function show(Request $request, int $id): OrderResource
    {
        return new OrderResource($this->find($request, $id)->expireIfDue());
    }

    /** Collects the payment. Idempotent: a paid order answers 200 without calling the gateway again. */
    public function capture(Request $request, int $id, PaymentGateway $gateway): JsonResponse|OrderResource
    {
        return DB::transaction(function () use ($request, $id, $gateway) {
            $order = $this->find($request, $id, lock: true)->expireIfDue();

            if ($order->status->isPaidOrLater()) {
                return new OrderResource($order);
            }
            if ($order->status !== OrderStatus::PendingPayment) {
                return ($order->status === OrderStatus::Expired ? ApiError::OrderExpired : ApiError::OrderNotPayable)->response();
            }

            // Lock the foods in id order (no deadlocks), then re-check stock and visibility before any money moves.
            $foods = Food::withTrashed()->whereIn('id', $order->items->pluck('food_id'))->orderBy('id')->lockForUpdate()->get()->keyBy('id');
            // Also re-check visibility: an admin hide or unlisted shop since creation must not be paid for. withTrashed: a food the
            // partner deleted while the order waited for payment still captures (MenuSoftDeleteTest); the stock check covers it.
            $visible = Food::withTrashed()->visibleToStudents()->whereIn('foods.id', $foods->keys())->pluck('foods.id');
            if ($order->items->contains(fn ($item) => ! $visible->contains($item->food_id)
                || CheckoutQuoter::stockProblem($foods[$item->food_id], $item->quantity) !== null)) {
                $order->update(['status' => OrderStatus::Failed]);

                return ApiError::OutOfStock->response();
            }

            $payment = $order->payment;
            $result = $gateway->capture($payment); // PaymentGatewayException rolls back: nothing changes
            $payment->payload = $result->payload;

            if (! $result->captured) {
                $payment->save(); // order stays pending_payment: the student can retry before it expires

                return ApiError::PaymentDeclined->response();
            }

            foreach ($order->items as $item) {
                $foods[$item->food_id]->decrement('stock', $item->quantity);
            }
            $order->update(['status' => OrderStatus::Paid, 'paid_at' => now(), 'pickup_token' => Order::newPickupToken()]);
            $payment->update(['status' => PaymentStatus::Captured, 'captured_at' => now(), 'capture_id' => $result->captureId]);

            return new OrderResource($order);
        });
    }

    public function cancel(Request $request, int $id): JsonResponse|OrderResource
    {
        return DB::transaction(function () use ($request, $id) {
            $order = $this->find($request, $id, lock: true)->expireIfDue();

            if ($order->status === OrderStatus::PendingPayment) {
                $order->update(['status' => OrderStatus::Cancelled]);
            } elseif ($order->status !== OrderStatus::Cancelled) {
                return ApiError::OrderNotPayable->response();
            }

            return new OrderResource($order);
        });
    }

    /** The student's own order; anyone else's is 404 (ModelNotFoundException). */
    private function find(Request $request, int $id, bool $lock = false): Order
    {
        $query = Order::query()->where('user_id', $request->user()->id)->with('merchant:id,name', 'items.rating', 'payment');

        return ($lock ? $query->lockForUpdate() : $query)->findOrFail($id);
    }
}
