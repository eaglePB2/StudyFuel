<?php

use App\Console\Commands\SweepLatePayments;
use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use App\Payments\PaymentGateway;
use App\Payments\StripeGateway;
use Illuminate\Console\Scheduling\Event;
use Illuminate\Console\Scheduling\Schedule;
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

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 2 order(s), refunded 0, 0 error(s).')->assertSuccessful();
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

    $this->artisan('payments:sweep-late')->expectsOutput('Checked 2 order(s), refunded 1, 1 error(s).')->assertSuccessful();

    expect($fine->payment->fresh()->status)->toBe(PaymentStatus::Refunded)
        ->and($broken->payment->fresh()->status)->toBe(PaymentStatus::Created);
    Log::shouldHaveReceived('warning')->once();
});

it('does not refund twice when the capture call or the webhook path got there first', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);

    app(App\Services\OrderCapture::class)->capture($order->id, null, app(StripeGateway::class)); // webhook path: refunds
    $this->artisan('payments:sweep-late')->expectsOutput('Checked 0 order(s), refunded 0, 0 error(s).')->assertSuccessful();

    expect($this->stripe->count('post', '/v1/refunds'))->toBe(1);
});

it('refunds only once when the order is refunded between the sweep selecting it and locking it', function () {
    [$order, $session] = endedStripeOrder($this);
    $this->stripe->pay($session);
    $capture = app(App\Services\OrderCapture::class);

    // Same call the sweep makes for an id it selected earlier: the row lock + status re-check answer "already refunded".
    expect($capture->refundIfPaid($order->id, app(StripeGateway::class)))->toBeTrue()
        ->and($capture->refundIfPaid($order->id, app(StripeGateway::class)))->toBeTrue()
        ->and($this->stripe->count('post', '/v1/refunds'))->toBe(1);
});

it('schedules payments:sweep-late every five minutes without overlapping', function () {
    $events = collect(app(Schedule::class)->events())->filter(fn (Event $e) => str_contains($e->command, 'payments:sweep-late'));

    expect($events)->toHaveCount(1)
        ->and($events->first()->expression)->toBe('*/5 * * * *')
        ->and($events->first()->withoutOverlapping)->toBeTrue();
});
