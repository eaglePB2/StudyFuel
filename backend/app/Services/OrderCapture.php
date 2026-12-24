<?php

namespace App\Services;

use App\Enums\ApiError;
use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Enums\RefundOutcome;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\Payment;
use App\Payments\PaymentGateway;
use App\Services\Admin\Audit;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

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
        if ($early instanceof JsonResponse && $gateway->paysBeforeCapture() && $this->refundIfPaid($orderId, $gateway) === RefundOutcome::Refunded) {
            return ApiError::PaymentRefunded->response();
        }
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

    /**
     * A provider that is paid before we capture (Stripe) may hold the student's money for an order that can no longer be paid:
     * it expired, was cancelled or replaced, or its slot/stock went. Ask the provider, and if it was paid, refund in full.
     * The order keeps its terminal status (expired, cancelled, failed): `refunded` means "was paid and fulfilled-or-not, undone by an admin"
     * and feeds sales, restock and the student's history, none of which applies to an order that never reached `paid`.
     * The payment row records the money: captured (we saw the charge), then refunded.
     *
     * The order row lock serialises webhook and capture call; the second sees `refunded` and just answers the same. The refund's
     * idempotency key (refund-{code}) covers a crash between the provider call and our save. A failed refund is logged and
     * left as `captured` on the dead order; the next webhook retry, capture call or `payments:sweep-late` run tries again.
     *
     * A provider that says the charge is already refunded (staff did it by hand) is recorded as `refunded` with no refund id, so the
     * order leaves the sweep's set instead of being retried and refused for days. The money is back either way.
     */
    public function refundIfPaid(int $orderId, PaymentGateway $gateway): RefundOutcome
    {
        return DB::transaction(function () use ($orderId, $gateway) {
            $order = Order::query()->with('payment')->lockForUpdate()->findOrFail($orderId);
            $payment = $order->payment;
            if ($order->status->isPaidOrLater() || $order->status === OrderStatus::Refunded) {
                return RefundOutcome::NothingToRefund; // paid, or refunded by an admin: not ours to undo
            }
            if ($payment->status === PaymentStatus::Refunded) {
                return RefundOutcome::Refunded;
            }

            if ($payment->capture_id === null) {
                $result = $gateway->capture($payment); // read-only: asks the provider; an unreachable provider throws and the caller retries
                $payment->payload = $result->payload;
                if (! $result->captured) {
                    $payment->save();

                    return RefundOutcome::NothingToRefund; // the student never paid: nothing to give back
                }
                $payment->update(['status' => PaymentStatus::Captured, 'captured_at' => now(), 'capture_id' => $result->captureId]);
            }

            $refund = $gateway->refund($payment, 'Order could not be completed');
            if ($refund->alreadyRefunded) {
                $payment->update(['status' => PaymentStatus::Refunded, 'refunded_at' => now()]);
                Log::notice("Order {$order->code} was already refunded at the provider; recorded as refunded.");
                $this->auditAutomaticRefund($order, $payment, true);

                return RefundOutcome::Refunded;
            }
            if (! $refund->ok) {
                Log::error("Order {$order->code} ({$order->status->value}) was paid at the provider but the automatic refund failed: {$refund->error}. Retried on the next webhook, capture call or late-payment sweep.");

                return RefundOutcome::Refused;
            }
            $payment->update([
                'status' => PaymentStatus::Refunded, 'refund_id' => $refund->refundId,
                'refund_status' => $refund->providerStatus, 'refunded_at' => now(),
            ]);
            $this->auditAutomaticRefund($order, $payment, false);

            return RefundOutcome::Refunded;
        });
    }

    /** One audit entry per automatic refund, written in the refund's own transaction, with no admin behind it ("System"). */
    private function auditAutomaticRefund(Order $order, Payment $payment, bool $alreadyRefunded): void
    {
        app(Audit::class)->recordSystem('order.refunded_automatically', $order, [
            'order_code' => [null, $order->code], 'amount_sen' => [null, $payment->amount_sen],
            'order_status' => [null, $order->status->value], 'already_refunded_at_provider' => [null, $alreadyRefunded],
        ]);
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
