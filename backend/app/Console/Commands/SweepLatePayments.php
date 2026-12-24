<?php

namespace App\Console\Commands;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Enums\RefundOutcome;
use App\Models\Order;
use App\Models\Payment;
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
 * Orders are taken least-recently-looked-at first (payments.updated_at, touched after every unresolved look), so a backlog of
 * orders that never resolve rotates through the batch instead of starving newer late payments (SF-P4-CHKO-154).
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
            // Least recently looked at first (see below), so a stuck order cannot hold the same 100 places run after run.
            ->orderBy(Payment::query()->select('updated_at')->whereColumn('payments.order_id', 'orders.id'))
            ->orderBy('id')
            ->limit(self::BATCH)
            ->pluck('id');

        foreach ($orders as $id) {
            try {
                $outcome = $capture->refundIfPaid($id, $gateway);
                $outcome === RefundOutcome::Refunded ? $refunded++ : null;
                $outcome === RefundOutcome::Refused ? $failed++ : null; // the student still has no money back
            } catch (Throwable $e) {
                $failed++; // unreachable Stripe or anything else: the order stays eligible for the next run
                $outcome = null;
                Log::warning("Late-payment sweep skipped order {$id}: {$e->getMessage()}");
            }
            if ($outcome !== RefundOutcome::Refunded) {
                // "Looked at just now": moves the order to the back of the queue. Not under the order lock on purpose: only this column changes.
                Payment::query()->where('order_id', $id)->update(['updated_at' => now()]);
            }
        }

        $this->info("Checked {$orders->count()} order(s), refunded {$refunded}, {$failed} error(s).");

        // Non-zero when a student's money is still held or Stripe could not be asked, so a monitor can alert. schedule:run turns the
        // exit code into a reported exception (ScheduleRunCommand.php:210-220) caught per event: other events and the next run still happen.
        return $failed > 0 ? self::FAILURE : self::SUCCESS;
    }
}
