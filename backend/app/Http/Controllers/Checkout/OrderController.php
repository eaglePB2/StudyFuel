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
use App\Exceptions\ApiException;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Payments\PaymentGateway;
use App\Payments\PaymentUrls;
use App\Services\CheckoutQuoter;
use App\Services\PickupSlots;
use App\Support\OrderCode;
use Carbon\CarbonImmutable;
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
        // the cancelling of the student's other pending orders. So does a slot_unavailable thrown below, whose
        // fresh quote is built after the rollback.
        try {
            return DB::transaction(fn () => $this->create($request, $quoter, $gateway, $user));
        } catch (ApiException $e) {
            if ($e->error !== ApiError::SlotUnavailable) {
                throw $e;
            }

            return $e->error->response(['quote' => $quoter->quote($request->integer('merchant_id'), $request->cartItems())]);
        }
    }

    private function create(CartRequest $request, CheckoutQuoter $quoter, PaymentGateway $gateway, User $user): JsonResponse
    {
        $quote = $quoter->quote($request->integer('merchant_id'), $request->cartItems());
        if (! $quote['can_order']) {
            return ApiError::CartInvalid->response(['quote' => $quote]);
        }

        // Serialise this student's orders: two concurrent checkouts cannot both cancel and create.
        User::query()->whereKey($user->id)->lockForUpdate()->first();
        $pending = Order::query()->where('user_id', $user->id)->where('status', OrderStatus::PendingPayment)->uncaptured();
        (clone $pending)->where('expires_at', '<=', now())->update(['status' => OrderStatus::Expired]);
        $pending->update(['status' => OrderStatus::Cancelled]);

        $pickupAt = $request->validated('pickup_at') === null ? null : CarbonImmutable::parse($request->validated('pickup_at'));
        if ($pickupAt !== null) { // merchant lock after the student lock; replaced orders above already freed their place
            $shop = Merchant::query()->with('hours')->lockForUpdate()->findOrFail($quote['merchant']['id']);
            if (! PickupSlots::onGrid($shop, $pickupAt, CarbonImmutable::now()) || PickupSlots::isFull($shop, $pickupAt)) {
                throw new ApiException(ApiError::SlotUnavailable);
            }
        }

        $order = Order::query()->create([
            'code' => OrderCode::unique(),
            'user_id' => $user->id,
            'merchant_id' => $quote['merchant']['id'],
            'status' => OrderStatus::PendingPayment,
            'total_sen' => $quote['total_sen'],
            'pickup_at' => $pickupAt?->utc(), // Eloquent stores the wall clock as given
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

    /**
     * Collects the payment. Idempotent: a paid order answers 200 without calling the gateway again. Three steps, so a
     * charge is never lost: (1) checks, (2) the gateway call, whose success is saved on its own, (3) finishing paid.
     * Once a capture id is stored, a retry skips the checks and the gateway and only runs step 3.
     */
    public function capture(Request $request, int $id, PaymentGateway $gateway): JsonResponse|OrderResource
    {
        $early = DB::transaction(function () use ($request, $id) {
            $order = $this->find($request, $id, lock: true);
            $order->expireIfDue();

            if ($order->status->isPaidOrLater()) {
                return new OrderResource($order);
            }
            if ($order->status !== OrderStatus::PendingPayment) {
                return ($order->status === OrderStatus::Expired ? ApiError::OrderExpired : ApiError::OrderNotPayable)->response();
            }
            if ($order->payment->capture_id !== null) {
                return null; // charged already: no stock or visibility check may undo that
            }

            // Lock order user -> order -> merchant -> foods. A slot that filled up or passed fails the order before any money moves.
            if ($order->pickup_at !== null && $this->slotGone($order)) {
                $order->update(['status' => OrderStatus::Failed]);

                return ApiError::SlotUnavailable->response();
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

            return null;
        });
        if ($early) {
            return $early;
        }

        $payment = Order::query()->where('user_id', $request->user()->id)->findOrFail($id)->payment;
        if ($payment->capture_id === null) {
            $result = $gateway->capture($payment); // PaymentGatewayException (502): nothing changed
            $payment->payload = $result->payload;

            if (! $result->captured) {
                $payment->save(); // order stays pending_payment: the student can retry before it expires

                return ApiError::PaymentDeclined->response();
            }
            // Its own short commit: from here the order is charged whatever happens next.
            $payment->update(['status' => PaymentStatus::Captured, 'captured_at' => now(), 'capture_id' => $result->captureId]);
        }

        return DB::transaction(function () use ($request, $id) {
            $order = $this->find($request, $id, lock: true);
            if ($order->status->isPaidOrLater()) {
                return new OrderResource($order); // a concurrent retry finished it
            }

            // shortcut: stock may have gone since the charge; clamp at 0 (CHECK stock >= 0) and let the stall sort out an oversell.
            $foods = Food::withTrashed()->whereIn('id', $order->items->pluck('food_id'))->orderBy('id')->lockForUpdate()->get()->keyBy('id');
            foreach ($order->items as $item) {
                $foods[$item->food_id]->update(['stock' => max(0, $foods[$item->food_id]->stock - $item->quantity)]);
            }
            $order->update(['status' => OrderStatus::Paid, 'paid_at' => now(), 'pickup_token' => Order::newPickupToken()]);

            return new OrderResource($order);
        });
    }

    public function cancel(Request $request, int $id): JsonResponse|OrderResource
    {
        return DB::transaction(function () use ($request, $id) {
            $order = $this->find($request, $id, lock: true)->expireIfDue();

            if ($order->status === OrderStatus::PendingPayment && ! $order->isCaptured()) {
                $order->update(['status' => OrderStatus::Cancelled]);
            } elseif ($order->status !== OrderStatus::Cancelled) {
                return ApiError::OrderNotPayable->response();
            }

            return new OrderResource($order);
        });
    }

    private function slotGone(Order $order): bool
    {
        $shop = Merchant::query()->lockForUpdate()->findOrFail($order->merchant_id);

        return $order->pickup_at->lessThanOrEqualTo(now()) || PickupSlots::isFull($shop, $order->pickup_at->toImmutable(), $order->id);
    }

    /** The student's own order; anyone else's is 404 (ModelNotFoundException). */
    private function find(Request $request, int $id, bool $lock = false): Order
    {
        $query = Order::query()->where('user_id', $request->user()->id)->with('merchant:id,name', 'items.rating', 'payment');

        return ($lock ? $query->lockForUpdate() : $query)->findOrFail($id);
    }
}
