<?php

use App\Console\Commands\SweepLatePayments;
use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Enums\RefundOutcome;
use App\Models\AdminAuditLog;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use App\Payments\PaymentGateway;
use App\Payments\StripeGateway;
use App\Services\OrderCapture;
use Illuminate\Console\Scheduling\Event;
use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Stripe\ApiRequestor;
use Tests\Support\StripeHttpFake;

/** Stripe is the active driver with an in-memory HTTP layer and NO webhook secret: the sweep is the only safety net. */
beforeEach(function () {
    freezeAt('10:00:00');
    $this->stripe = new StripeHttpFake;
    ApiRequestor::setHttpClient($this->stripe);
    config(['services.payment_driver' => 'stripe', 'services.stripe.secret' => 'sk_test_x', 'services.stripe.webhook_secret' => '']);
    app()->forgetInstance(PaymentGateway::class);
    app()->forgetInstance(StripeGateway::class);
});

afterEach(fn () => ApiRequestor::setHttpClient(null));

/** An order made through the API (so it has a real Stripe session in the fake), then ended with `$status`. @return array{0: Order, 1: string} order, session id */
function endedStripeOrder(object $test, OrderStatus $status = OrderStatus::Expired): array
{
    $shop = mkOpenShop(['slot_capacity' => 1]);
    $food = mkFood($shop, ['price_sen' => 850, 'stock' => 5]);
    $id = $test->postJson('/api/v1/orders', cartBody($shop, [[$food, 2]]), bearer(User::factory()->create()))->assertCreated()->json('data.id');
    Order::findOrFail($id)->update(['status' => $status] + match ($status) {
        OrderStatus::Paid => ['paid_at' => now(), 'pickup_token' => Order::newPickupToken()],
        OrderStatus::Refunded => ['paid_at' => now(), 'pickup_token' => Order::newPickupToken(), 'refunded_at' => now(), 'refund_reason' => 'Admin refund'],
        default => [],
    });

    return [Order::findOrFail($id), Payment::where('order_id', $id)->firstOrFail()->provider_order_id];
}

it('refunds a payment made after the order ended, once, and leaves the order status alone', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 1 order(s), refunded 1, 0 error(s).')->assertSuccessful();
    $this->artisan('payments:sweep-late')->expectsOutput('Checked 0 order(s), refunded 0, 0 error(s).')->assertSuccessful();

    $payment = $order->payment->fresh();
    expect($payment->status)->toBe(PaymentStatus::Refunded)
        ->and($payment->capture_id)->toBe('pi_test_1')
        ->and($payment->refund_id)->toBe('re_test_1')
        ->and($order->fresh()->status)->toBe(OrderStatus::Expired)
        ->and($this->stripe->count('post', '/v1/refunds'))->toBe(1);
});

it('refunds failed and cancelled orders too', function (OrderStatus $status) {
    [$order, $session] = endedStripeOrder($this, $status);
    $this->stripe->pay($session);

    $this->artisan('payments:sweep-late')->assertSuccessful();

    expect($order->payment->fresh()->status)->toBe(PaymentStatus::Refunded);
})->with([OrderStatus::Failed, OrderStatus::Cancelled]);

it('leaves an unpaid session alone and stops asking once Stripe says it expired', function () {
    [$order, $session] = endedStripeOrder($this);

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 1 order(s), refunded 0, 0 error(s).')->assertSuccessful();
    expect($order->payment->fresh()->status)->toBe(PaymentStatus::Created)
        ->and($this->stripe->count('post', '/v1/refunds'))->toBe(0);

    $this->stripe->sessions[$session]['status'] = 'expired';
    $this->artisan('payments:sweep-late')->assertSuccessful();        // learns it is expired
    $this->artisan('payments:sweep-late')->expectsOutput('Checked 0 order(s), refunded 0, 0 error(s).')->assertSuccessful();
    expect($this->stripe->count('get', '/v1/checkout/sessions/'))->toBe(2);
});

it('ignores live, paid, admin-refunded and already refunded orders, other drivers, and orders past the window', function () {
    [$pending, $s1] = endedStripeOrder($this, OrderStatus::PendingPayment);
    [$paid, $s2] = endedStripeOrder($this, OrderStatus::Paid);
    [$adminRefunded, $s3] = endedStripeOrder($this, OrderStatus::Refunded);
    [$done, $s4] = endedStripeOrder($this);
    $done->payment->update(['status' => PaymentStatus::Refunded]);
    [$paypal, $s5] = endedStripeOrder($this);
    $paypal->payment->update(['driver' => 'paypal']);
    [$old, $s6] = endedStripeOrder($this);
    $old->forceFill(['created_at' => now()->subDays(SweepLatePayments::WINDOW_DAYS)->subMinute()])->save();
    foreach ([$s1, $s2, $s3, $s4, $s5, $s6] as $s) {
        $this->stripe->pay($s);
    }

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 0 order(s), refunded 0, 0 error(s).')->assertSuccessful();

    expect($this->stripe->count('post', '/v1/refunds'))->toBe(0);
});

it('survives a Stripe refund failure, keeps the order eligible and succeeds on the next run', function () {
    [$order, $session] = endedStripeOrder($this);
    [$other, $session2] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $this->stripe->pay($session2, 'pi_test_2');
    $this->stripe->refundStatus = 'fail';

    // Stripe refused both: the summary counts them and the exit code says so (SF-P4-CHKO-156).
    $this->artisan('payments:sweep-late')->expectsOutput('Checked 2 order(s), refunded 0, 2 error(s).')->assertExitCode(1);
    expect($order->payment->fresh()->status)->toBe(PaymentStatus::Captured)
        ->and($other->payment->fresh()->status)->toBe(PaymentStatus::Captured);

    $this->stripe->refundStatus = 'succeeded';
    $this->artisan('payments:sweep-late')->expectsOutput('Checked 2 order(s), refunded 2, 0 error(s).')->assertSuccessful();
    expect($order->payment->fresh()->status)->toBe(PaymentStatus::Refunded)
        ->and($other->payment->fresh()->status)->toBe(PaymentStatus::Refunded);
});

it('logs a Stripe outage on one order and carries on with the rest', function () {
    [$broken, $s1] = endedStripeOrder($this);
    [$fine, $s2] = endedStripeOrder($this);
    $this->stripe->pay($s2, 'pi_test_2');
    unset($this->stripe->sessions[$s1]); // the fake has no route for it: the retrieve throws, like an unreachable Stripe
    Log::spy();

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 2 order(s), refunded 1, 1 error(s).')->assertExitCode(1);

    expect($fine->payment->fresh()->status)->toBe(PaymentStatus::Refunded)
        ->and($broken->payment->fresh()->status)->toBe(PaymentStatus::Created);
    Log::shouldHaveReceived('warning')->once();
});

it('does not refund twice when the capture call or the webhook path got there first', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);

    app(OrderCapture::class)->capture($order->id, null, app(StripeGateway::class)); // webhook path: refunds
    $this->artisan('payments:sweep-late')->expectsOutput('Checked 0 order(s), refunded 0, 0 error(s).')->assertSuccessful();

    expect($this->stripe->count('post', '/v1/refunds'))->toBe(1);
});

it('answers "refunded" on a second call for the same order without a second Stripe refund', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $capture = app(OrderCapture::class);

    // Sequential, not a race: this pins the status re-check. A true multi-process race is not reproduced (see SF-P4-CHKO-155).
    expect($capture->refundIfPaid($order->id, app(StripeGateway::class)))->toBe(RefundOutcome::Refunded)
        ->and($capture->refundIfPaid($order->id, app(StripeGateway::class)))->toBe(RefundOutcome::Refunded)
        ->and($this->stripe->count('post', '/v1/refunds'))->toBe(1);
});

it('does not touch Stripe for an id the sweep selected that was refunded or paid before the lock was taken', function (string $change) {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $capture = app(OrderCapture::class);
    $ids = [$order->id]; // what the sweep's select returned

    // Someone gets there first, through the models, after the select and before refundIfPaid locks the row.
    match ($change) {
        'payment refunded' => $order->payment->update(['status' => PaymentStatus::Refunded]),
        'order refunded by an admin' => $order->update(['status' => OrderStatus::Refunded, 'paid_at' => now(), 'pickup_token' => Order::newPickupToken(), 'refunded_at' => now(), 'refund_reason' => 'Admin refund']),
    };

    foreach ($ids as $id) {
        $capture->refundIfPaid($id, app(StripeGateway::class));
    }

    expect($this->stripe->count('post', '/v1/refunds'))->toBe(0)
        ->and($this->stripe->count('get', '/v1/checkout/sessions/'))->toBe(0);
})->with(['payment refunded', 'order refunded by an admin']);

it('sends the refund-{code} idempotency key so a retried refund cannot refund twice at Stripe', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);

    $this->artisan('payments:sweep-late')->assertSuccessful();

    $refunds = array_values(array_filter($this->stripe->calls, fn ($c) => $c['path'] === '/v1/refunds'));
    expect($refunds)->toHaveCount(1)
        ->and($refunds[0]['headers'])->toContain("Idempotency-Key: refund-{$order->code}");
});

it('records a payment Stripe says is already refunded (by hand in the dashboard) as refunded and stops asking', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $this->stripe->refundStatus = 'already_refunded';

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 1 order(s), refunded 1, 0 error(s).')->assertSuccessful();
    $this->artisan('payments:sweep-late')->expectsOutput('Checked 0 order(s), refunded 0, 0 error(s).')->assertSuccessful();

    $payment = $order->payment->fresh();
    expect($payment->status)->toBe(PaymentStatus::Refunded)
        ->and($payment->refund_id)->toBeNull()
        ->and($payment->refunded_at)->not->toBeNull()
        ->and($order->fresh()->status)->toBe(OrderStatus::Expired)
        ->and($this->stripe->count('post', '/v1/refunds'))->toBe(1);
});

it('does not take a Stripe refusal for another reason as "already refunded"', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $this->stripe->refundStatus = 'fail';

    $this->artisan('payments:sweep-late')->assertExitCode(1);

    expect($order->payment->fresh()->status)->toBe(PaymentStatus::Captured);
});

it('lets a newer late payment through behind a full batch of orders that never resolve', function () {
    // BATCH unpaid orders (Stripe keeps answering "open"), then one paid late: oldest-first-by-id would never reach it.
    $stuck = collect(range(1, SweepLatePayments::BATCH))->map(fn () => endedStripeOrder($this)[0]);
    [$late, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);

    $this->travel(1)->minutes(); // a look is only visible once the clock has moved on from the orders' creation
    $this->artisan('payments:sweep-late')->expectsOutput('Checked '.SweepLatePayments::BATCH.' order(s), refunded 0, 0 error(s).')->assertSuccessful();
    expect($late->payment->fresh()->status)->toBe(PaymentStatus::Created)  // not in the first batch
        ->and($stuck->first()->payment->fresh()->updated_at->gt($late->payment->fresh()->updated_at))->toBeTrue();

    $this->travel(1)->minutes();
    $this->artisan('payments:sweep-late')->expectsOutput('Checked '.SweepLatePayments::BATCH.' order(s), refunded 1, 0 error(s).')->assertSuccessful(); // the late one first, then 99 stuck
    expect($late->payment->fresh()->status)->toBe(PaymentStatus::Refunded);
});

it('does not call Stripe and counts every order as an error when STRIPE_SECRET is empty', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    config(['services.stripe.secret' => '']);
    app()->forgetInstance(PaymentGateway::class);
    app()->forgetInstance(StripeGateway::class);
    $before = count($this->stripe->calls);

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 1 order(s), refunded 0, 1 error(s).')->assertExitCode(1);

    expect(count($this->stripe->calls))->toBe($before)
        ->and($order->payment->fresh()->status)->toBe(PaymentStatus::Created);
});

it('schedules payments:sweep-late every five minutes without overlapping', function () {
    $events = collect(app(Schedule::class)->events())->filter(fn (Event $e) => str_contains($e->command, 'payments:sweep-late'));

    expect($events)->toHaveCount(1)
        ->and($events->first()->expression)->toBe('*/5 * * * *')
        ->and($events->first()->withoutOverlapping)->toBeTrue()
        ->and($events->first()->expiresAt)->toBe(10); // Laravel's default is 1440 minutes: a killed run would block the sweep for a day
});

it('gives orders:expire a short overlap lock as well', function () {
    $event = collect(app(Schedule::class)->events())->first(fn (Event $e) => str_contains($e->command, 'orders:expire'));

    expect($event->withoutOverlapping)->toBeTrue()->and($event->expiresAt)->toBe(5);
});

it('writes one system audit entry per automatic refund, and none for the next runs', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);

    $this->artisan('payments:sweep-late')->assertSuccessful();
    $this->artisan('payments:sweep-late')->assertSuccessful();

    $entry = AdminAuditLog::where('action', 'order.refunded_automatically')->sole();
    expect($entry->admin_id)->toBeNull()
        ->and($entry->subject_type)->toBe($order->getMorphClass())->and($entry->subject_id)->toBe($order->id)
        ->and($entry->changes['order_code'])->toBe([null, $order->code])
        ->and($entry->changes['order_status'])->toBe([null, 'expired'])
        ->and($entry->changes['already_refunded_at_provider'])->toBe([null, false]);
});

it('audits a charge Stripe says was already refunded, flagged as such', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $this->stripe->refundStatus = 'already_refunded';

    $this->artisan('payments:sweep-late')->assertSuccessful();
    $this->artisan('payments:sweep-late')->assertSuccessful();

    expect(AdminAuditLog::sole()->changes['already_refunded_at_provider'])->toBe([null, true]);
});

it('writes no audit entry when nothing was refunded or Stripe refused', function () {
    [$unpaid] = endedStripeOrder($this);
    [$refused, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $this->stripe->refundStatus = 'fail';

    $this->artisan('payments:sweep-late')->assertExitCode(1);

    expect(AdminAuditLog::count())->toBe(0);
});

it('rolls the audit entry back with the refund when the transaction fails', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    // The audit row is written inside the refund's transaction: a failure after it must leave neither behind.
    DB::beginTransaction();
    app(OrderCapture::class)->refundIfPaid($order->id, app(StripeGateway::class));
    DB::rollBack();

    expect(AdminAuditLog::count())->toBe(0)->and($order->payment->fresh()->status)->not->toBe(PaymentStatus::Refunded);
});
