<?php

namespace App\Console\Commands;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Payments\StripeGateway;
use App\Services\OrderCapture;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Refunds Stripe money held for orders that ended (expired, failed, cancelled) before the student's payment reached us
 * (docs/payments/stripe.md, SF-P4-CHKO-131). Needs no webhook: it asks Stripe about every recent dead order whose payment
 * is not yet refunded, through the same OrderCapture::refundIfPaid the capture call and the webhook use (row lock, status
 * re-check, idempotency key refund-{code}), so a run racing either of them, or another run, refunds once.
 */
class SweepLatePayments extends Command
{
    protected $signature = 'payments:sweep-late';

    protected $description = 'Refund Stripe payments made for orders that had already ended';

    /** Look-back for an order's creation. A Stripe session lives 31 minutes; the rest is slack for gateway outages and failed refunds. */
    public const WINDOW_DAYS = 3;

    /** Orders looked at per run: a backlog is cleared over several runs and a Stripe outage cannot make one run endless. */
    public const BATCH = 100;

    public function handle(OrderCapture $capture, StripeGateway $gateway): int
    {
        $refunded = $failed = 0;
        $orders = Order::query()
            ->whereIn('status', [OrderStatus::Expired, OrderStatus::Failed, OrderStatus::Cancelled])
            ->where('created_at', '>=', now()->subDays(self::WINDOW_DAYS))
            ->whereHas('payment', fn ($p) => $p->where('driver', 'stripe')
                ->where('status', '!=', PaymentStatus::Refunded)
                // A session Stripe reports as expired can never be paid: nothing left to look for.
                ->whereRaw("coalesce(payload->>'status', '') != 'expired'"))
            ->orderBy('id')
            ->limit(self::BATCH)
            ->pluck('id');

        foreach ($orders as $id) {
            try {
                $capture->refundIfPaid($id, $gateway) ? $refunded++ : null;
            } catch (Throwable $e) {
                $failed++; // unreachable Stripe or anything else: the order stays eligible for the next run
                Log::warning("Late-payment sweep skipped order {$id}: {$e->getMessage()}");
            }
        }

        $this->info("Checked {$orders->count()} order(s), refunded {$refunded}, {$failed} error(s).");

        return self::SUCCESS;
    }
}
