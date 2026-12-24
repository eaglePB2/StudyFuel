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
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Payments\PaymentGateway;
use App\Payments\PaymentUrls;
use App\Services\CheckoutQuoter;
use App\Services\OrderCapture;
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
        // Before anything is cancelled or created: the provider's smallest charge (Stripe MYR 2.00) would otherwise surface as a generic 502.
        if ($quote['total_sen'] < $gateway->minimumAmountSen()) {
            return ApiError::AmountTooSmall->response(['minimum_sen' => $gateway->minimumAmountSen(), 'quote' => $quote]);
        }

        // Serialise this student's orders: two concurrent checkouts cannot both cancel and create.
        User::query()->whereKey($user->id)->lockForUpdate()->first();
        $pending = Order::query()->where('user_id', $user->id)->where('status', OrderStatus::PendingPayment)->uncaptured();
        Order::query()->where('user_id', $user->id)->expirable()->update(['status' => OrderStatus::Expired]);
        $pending->update(['status' => OrderStatus::Cancelled]);

        $pickupAt = $request->validated('pickup_at') === null ? null : CarbonImmutable::parse($request->validated('pickup_at'));
        if ($pickupAt !== null) { // merchant lock after the student lock; replaced orders above already freed their place
            // FOR NO KEY UPDATE, not FOR UPDATE: held across the gateway call, it must not block the FOR KEY SHARE of every other order insert for this stall.
            $shop = Merchant::query()->with('hours')->lockForNoKeyUpdate()->findOrFail($quote['merchant']['id']);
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

    /** Collects the payment (the three steps live in OrderCapture). Idempotent: a paid order answers 200 without calling the gateway again. */
    public function capture(Request $request, int $id, PaymentGateway $gateway, OrderCapture $capture): JsonResponse|OrderResource
    {
        $result = $capture->capture($id, $request->user()->id, $gateway);

        return $result instanceof Order ? new OrderResource($result) : $result;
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

    /** The student's own order; anyone else's is 404 (ModelNotFoundException). */
    private function find(Request $request, int $id, bool $lock = false): Order
    {
        $query = Order::query()->where('user_id', $request->user()->id)->with('merchant:id,name', 'items.rating', 'payment');

        return ($lock ? $query->lockForUpdate() : $query)->findOrFail($id);
    }
}
