<?php

namespace App\Services;

use App\Enums\ApiError;
use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\Order;
use App\Payments\PaymentGateway;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

/**
 * Collects the payment of an order (docs/api/checkout-v1.md, `POST /orders/{id}/capture`). One code path for the
 * student's capture call and for a provider webhook, so either order of the two gives exactly one payment.
 *
 * Three steps, so a charge is never lost: (1) checks, (2) the gateway call, whose success is saved on its own,
 * (3) finishing paid. Once a capture id is stored, a retry skips the checks and the gateway and only runs step 3.
 * Error answers are returned (not thrown) so a status change made on the way, e.g. `failed`, is committed.
 */
class OrderCapture
{
    /** @param  int|null  $userId  the student's id (another student's order is a 404), or null for a verified webhook */
    public function capture(int $orderId, ?int $userId, PaymentGateway $gateway): Order|JsonResponse
    {
        $early = DB::transaction(function () use ($orderId, $userId) {
            $order = $this->find($orderId, $userId, lock: true);
            $order->expireIfDue();

            if ($order->status->isPaidOrLater()) {
                return $order;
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

        $payment = $this->find($orderId, $userId)->payment;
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

        return DB::transaction(function () use ($orderId, $userId) {
            $order = $this->find($orderId, $userId, lock: true);
            if ($order->status->isPaidOrLater()) {
                return $order; // a concurrent retry (or the webhook) finished it
            }

            // shortcut: stock may have gone since the charge; clamp at 0 (CHECK stock >= 0) and let the stall sort out an oversell.
            $foods = Food::withTrashed()->whereIn('id', $order->items->pluck('food_id'))->orderBy('id')->lockForUpdate()->get()->keyBy('id');
            foreach ($order->items as $item) {
                $foods[$item->food_id]->update(['stock' => max(0, $foods[$item->food_id]->stock - $item->quantity)]);
            }
            $order->update(['status' => OrderStatus::Paid, 'paid_at' => now(), 'pickup_token' => Order::newPickupToken()]);

            return $order;
        });
    }

    private function slotGone(Order $order): bool
    {
        $shop = Merchant::query()->lockForUpdate()->findOrFail($order->merchant_id);

        return $order->pickup_at->lessThanOrEqualTo(now()) || PickupSlots::isFull($shop, $order->pickup_at->toImmutable(), $order->id);
    }

    private function find(int $orderId, ?int $userId, bool $lock = false): Order
    {
        $query = Order::query()->with('merchant:id,name', 'items.rating', 'payment')->when($userId !== null, fn ($q) => $q->where('user_id', $userId));

        return ($lock ? $query->lockForUpdate() : $query)->findOrFail($orderId);
    }
}
