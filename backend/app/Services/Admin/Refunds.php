<?php

namespace App\Services\Admin;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Food;
use App\Models\Order;
use App\Notifications\OrderRefunded;
use App\Payments\PaymentGateway;
use Illuminate\Support\Facades\DB;

/**
 * Full refund of a paid order (docs/admin/af-p3-orders.md). The gateway is called while the order row is locked, so a
 * stall cannot advance or hand over the order mid-refund; the provider's idempotency key (refund-{code}) makes a retry safe.
 * Refusals and a failed refund throw AccountRuleException with a message safe to show the admin.
 */
class Refunds
{
    public function __construct(private readonly Audit $audit, private readonly PaymentGateway $gateway) {}

    /** Stock goes back only when the stall had not started the order. */
    public static function restocks(Order $order): bool
    {
        return $order->status === OrderStatus::Paid;
    }

    public static function refundable(Order $order): bool
    {
        return $order->status->isRefundable() && $order->payment?->status === PaymentStatus::Captured && $order->payment->capture_id !== null;
    }

    public function refund(Order $order, string $reason): void
    {
        $reason = trim($reason);
        if (mb_strlen($reason) < 5 || mb_strlen($reason) > 300) {
            throw new AccountRuleException('Give a reason of 5 to 300 characters.');
        }

        DB::transaction(function () use ($order, $reason): void {
            $locked = Order::query()->with('payment', 'items', 'merchant:id,name')->lockForUpdate()->findOrFail($order->getKey());
            if (! self::refundable($locked)) {
                throw new AccountRuleException("This order can't be refunded");
            }

            $payment = $locked->payment;
            $result = $this->gateway->refund($payment, $reason);
            if (! $result->ok && ! $result->alreadyRefunded) {
                throw new AccountRuleException('The payment provider could not refund this order. Nothing was changed. Try again later.');
            }

            $previous = $locked->status;
            $restock = self::restocks($locked);
            $locked->update(['status' => OrderStatus::Refunded, 'refunded_at' => now(), 'refund_reason' => $reason]);
            // alreadyRefunded: staff refunded the charge by hand at the provider. The money is back, so record it (no refund id).
            $payment->update([
                'status' => PaymentStatus::Refunded, 'refund_id' => $result->refundId,
                'refund_status' => $result->providerStatus, 'refunded_at' => now(),
            ]);
            if ($restock) {
                // Lock in id order like capture does, trashed foods included: a removed food still owns its stock.
                $foods = Food::withTrashed()->whereIn('id', $locked->items->pluck('food_id'))->orderBy('id')->lockForUpdate()->get()->keyBy('id');
                foreach ($locked->items as $item) {
                    $foods[$item->food_id]->increment('stock', $item->quantity);
                }
            }

            $this->audit->record('order.refunded', $locked, [
                'order_code' => [null, $locked->code], 'amount_sen' => [null, $payment->amount_sen],
                'previous_status' => [null, $previous->value], 'restocked' => [null, $restock],
                ...($result->alreadyRefunded ? ['already_refunded_at_provider' => [null, true]] : []),
            ]);

            $locked->user->notify(new OrderRefunded($locked->code, $locked->merchant->name, $payment->amount_sen, $reason));
        });
    }
}
