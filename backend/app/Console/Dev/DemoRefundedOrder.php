<?php

namespace App\Console\Dev;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Payments\FakeGateway;
use App\Support\OrderCode;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

/**
 * Dev hook for the app's integration test and the admin e2e run (docs/admin/af-p3-notes.md): orders of the seeded
 * student at the demo shop Kopi Corner. Registered only in local/testing (AppServiceProvider). Writes no audit entry.
 *   no option      the same refunded order every time (SF-DEMRFD, fictional)
 *   --refundable   a fresh paid order the admin panel can refund; --fail makes its refund fail (code SF-FAILxx)
 *                  --no-capture leaves capture_id empty (the panel shows the "refund it at the payment provider" notice instead)
 */
class DemoRefundedOrder extends Command
{
    public const CODE = 'SF-DEMRFD';

    public const REASON = 'Demo: the stall ran out of rice';

    protected $signature = 'studyfuel:demo-refunded-order {--refundable : Create a new paid order instead} {--fail : With --refundable: its refund fails in the fake gateway} {--no-capture : With --refundable: no payment capture id is recorded, so the panel cannot refund it}';

    protected $description = 'Dev only: a refunded demo order for the seeded student (or --refundable: a new paid one)';

    public function handle(): int
    {
        $shop = Merchant::where('name', DemoAdminHide::SHOP)->first();
        $food = $shop?->foods()->onMenu()->orderBy('id')->first();
        $student = User::where('email', 'student@studyfuel.test')->first();
        if (! $food || ! $student) {
            $this->error('Seed the demo data first: php artisan db:seed');

            return self::FAILURE;
        }

        $refundable = (bool) $this->option('refundable');
        $code = $refundable
            ? OrderCode::unique($this->option('fail') ? fn () => FakeGateway::FAIL_CODE_PREFIX.random_int(10, 99) : null)
            : self::CODE;
        if (! $refundable && Order::where('code', $code)->exists()) {
            $this->info("{$code}: already there");

            return self::SUCCESS;
        }

        DB::transaction(function () use ($code, $shop, $food, $student, $refundable) {
            $order = Order::factory()->status($refundable ? OrderStatus::Paid : OrderStatus::Collected)->create([
                'code' => $code, 'user_id' => $student->id, 'merchant_id' => $shop->id, 'total_sen' => $food->price_sen,
            ]);
            $order->items()->create(['food_id' => $food->id, 'name' => $food->name, 'unit_price_sen' => $food->price_sen, 'quantity' => 1, 'line_total_sen' => $food->price_sen]);
            $order->payment()->create([
                'driver' => 'fake', 'provider_order_id' => 'FAKE-'.strtoupper(bin2hex(random_bytes(6))), 'status' => PaymentStatus::Captured,
                'amount_sen' => $order->total_sen, 'captured_at' => $order->paid_at, 'capture_id' => $this->option('no-capture') ? null : 'FAKE-CAP-'.strtoupper(bin2hex(random_bytes(6))),
            ]);
            if (! $refundable) {
                $order->update(['status' => OrderStatus::Refunded, 'refunded_at' => now(), 'refund_reason' => self::REASON]);
                $order->payment->update(['status' => PaymentStatus::Refunded, 'refund_id' => 'FAKE-REF-DEMO', 'refund_status' => 'COMPLETED', 'refunded_at' => now()]);
            }
        });
        $this->info($code.($refundable ? ': paid, ready to refund' : ': refunded'));

        return self::SUCCESS;
    }
}
