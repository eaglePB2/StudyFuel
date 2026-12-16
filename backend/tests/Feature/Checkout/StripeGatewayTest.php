<?php

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use App\Payments\PaymentGateway;
use App\Payments\PaymentGatewayException;
use App\Payments\StripeGateway;
use App\Services\Admin\AccountRuleException;
use App\Services\Admin\Refunds;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Stripe\ApiRequestor;
use Tests\Support\StripeHttpFake;

/** Stripe is the active driver, its HTTP layer is in memory (no network), and the webhook secret is a test one. */
beforeEach(function () {
    freezeAt('10:00:00');
    $this->stripe = new StripeHttpFake;
    ApiRequestor::setHttpClient($this->stripe);
    config(['services.payment_driver' => 'stripe', 'services.stripe.secret' => 'sk_test_x', 'services.stripe.webhook_secret' => 'whsec_test']);
    app()->forgetInstance(PaymentGateway::class);
    app()->forgetInstance(StripeGateway::class);
});

afterEach(fn () => ApiRequestor::setHttpClient(null));

/** A pending order of 2 x a food with stock 5 (price 850), made through the API; its Stripe session id comes back too. */
function stripePending(object $test, ?array $extra = null): array
{
    $shop = mkOpenShop(['slot_capacity' => 1]);
    $food = mkFood($shop, ['price_sen' => 850, 'stock' => 5]);
    $headers = bearer(User::factory()->create());
    $response = $test->postJson('/api/v1/orders', cartBody($shop, [[$food, 2]]) + ($extra ?? []), $headers)->assertCreated();

    return [$response->json('data.id'), $food, $headers, Payment::where('order_id', $response->json('data.id'))->firstOrFail()->provider_order_id, $shop];
}

/** What Stripe's POST to our webhook looks like: signed with `$secret` the way Stripe does it. */
function stripeWebhook(object $test, string $sessionId, ?string $secret = 'whsec_test', string $type = 'checkout.session.completed', ?int $at = null)
{
    $payload = json_encode(['id' => 'evt_1', 'object' => 'event', 'type' => $type, 'data' => ['object' => ['id' => $sessionId, 'object' => 'checkout.session']]]);
    $server = ['CONTENT_TYPE' => 'application/json'];
    if ($secret !== null) {
        $t = $at ?? time();
        $server['HTTP_STRIPE_SIGNATURE'] = "t={$t},v1=".hash_hmac('sha256', "{$t}.{$payload}", $secret);
    }

    return $test->call('POST', '/webhooks/stripe', [], [], [], $server, $payload);
}

describe('create', function () {
    it('creates a MYR payment-mode session from the server total, with the order in metadata and an idempotency key', function () {
        [$id, , , $session] = stripePending($this);

        $order = Order::findOrFail($id);
        $call = $this->stripe->creates()[0];
        expect($call['params']['mode'])->toBe('payment')
            ->and($call['params']['line_items'][0]['price_data']['currency'])->toBe('myr')
            ->and($call['params']['line_items'][0]['price_data']['unit_amount'])->toBe(1700)->and($order->total_sen)->toBe(1700)
            ->and($call['params']['client_reference_id'])->toBe((string) $id)
            ->and($call['params']['metadata'])->toBe(['order_id' => (string) $id, 'order_code' => $order->code])
            ->and($call['params']['success_url'])->toBe(url('/payments/return').'?order='.$id)
            ->and($call['params']['cancel_url'])->toBe(url('/payments/cancel').'?order='.$id)
            ->and($call['headers'])->toContain("Idempotency-Key: order-{$order->code}");

        $payment = Payment::where('order_id', $id)->firstOrFail();
        expect($payment->driver)->toBe('stripe')->and($payment->provider_order_id)->toBe($session)->and($payment->status)->toBe(PaymentStatus::Created)
            ->and(json_encode($payment->payload))->not->toContain('checkout.stripe.com');
    });

    it('hands the Stripe page to the app as approve_url, next to the usual return and cancel urls', function () {
        $shop = mkOpenShop();
        $food = mkFood($shop, ['price_sen' => 850]);

        $this->postJson('/api/v1/orders', cartBody($shop, [[$food, 1]]), bearer(User::factory()->create()))->assertCreated()
            ->assertJsonPath('payment.approve_url', 'https://checkout.stripe.com/c/pay/cs_test_1')
            ->assertJsonPath('payment.return_url', fn ($url) => str_contains($url, '/payments/return?order='));
    });

    it('answers 502 and saves nothing when Stripe has no key', function () {
        config(['services.stripe.secret' => '']);
        app()->forgetInstance(PaymentGateway::class);
        app()->forgetInstance(StripeGateway::class);
        $shop = mkOpenShop();
        $food = mkFood($shop);

        $this->postJson('/api/v1/orders', cartBody($shop, [[$food, 1]]), bearer(User::factory()->create()))->assertStatus(502)->assertJsonPath('code', 'payment_gateway_error');
        expect(Order::count())->toBe(0);
    });
});

describe('capture', function () {
    it('pays an order whose session is paid, storing the PaymentIntent id as the capture id', function () {
        [$id, $food, $headers, $session] = stripePending($this);
        $this->stripe->pay($session, 'pi_test_42');

        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');

        $payment = Payment::where('order_id', $id)->firstOrFail();
        expect($payment->status)->toBe(PaymentStatus::Captured)->and($payment->capture_id)->toBe('pi_test_42')->and($payment->captured_at)->not->toBeNull()
            ->and($food->fresh()->stock)->toBe(3)->and(Order::find($id)->status)->toBe(OrderStatus::Paid);
    });

    it('does not pay an unpaid session: 422 payment_declined, the order stays retryable', function () {
        [$id, $food, $headers, $session] = stripePending($this);

        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'payment_declined');

        expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment)->and(Payment::where('order_id', $id)->first()->capture_id)->toBeNull()
            ->and($food->fresh()->stock)->toBe(5);

        $this->stripe->pay($session);
        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');
    });

    it('leaves a cancelled order cancelled and never asks Stripe about it', function () {
        [$id, , $headers] = stripePending($this);

        $this->postJson("/api/v1/orders/{$id}/cancel", [], $headers)->assertOk()->assertJsonPath('data.status', 'cancelled');
        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'order_not_payable');

        expect($this->stripe->count('get', '/v1/checkout/sessions'))->toBe(0)->and(Payment::where('order_id', $id)->first()->capture_id)->toBeNull();
    });

    it('is idempotent: a second capture answers 200 and does not ask Stripe again', function () {
        [$id, $food, $headers, $session] = stripePending($this);
        $this->stripe->pay($session);

        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk();
        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');

        expect($this->stripe->count('get', '/v1/checkout/sessions'))->toBe(1)->and($food->fresh()->stock)->toBe(3);
    });

    it('answers 502 and changes nothing when the paid session does not match the order total', function () {
        [$id, , $headers, $session] = stripePending($this);
        $this->stripe->pay($session);
        $this->stripe->sessions[$session]['amount_total'] = 1;

        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertStatus(502)->assertJsonPath('code', 'payment_gateway_error');

        expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment)->and(Payment::where('order_id', $id)->first()->capture_id)->toBeNull();
    });

    it('fails the order and never calls Stripe when the pickup slot filled up meanwhile', function () {
        [$id, , $headers] = stripePending($this, ['pickup_at' => '2026-11-30T10:30:00+08:00']);
        $order = Order::findOrFail($id);
        mkOrder(User::factory()->create(), OrderStatus::Paid, ['pickup_at' => $order->pickup_at], mkFood(Merchant::findOrFail($order->merchant_id))); // the only place is gone
        $before = $this->stripe->count('get', '/v1/checkout/sessions');

        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'slot_unavailable');

        expect(Order::find($id)->status)->toBe(OrderStatus::Failed)->and($this->stripe->count('get', '/v1/checkout/sessions'))->toBe($before);
    });
});

describe('webhook', function () {
    it('marks the order paid on a validly signed checkout.session.completed', function () {
        [$id, $food, , $session] = stripePending($this);
        $this->stripe->pay($session, 'pi_test_7');

        stripeWebhook($this, $session)->assertOk();

        $order = Order::findOrFail($id);
        expect($order->status)->toBe(OrderStatus::Paid)->and($order->payment->capture_id)->toBe('pi_test_7')->and($food->fresh()->stock)->toBe(3);
    });

    it('asks Stripe itself: a signed event for a session that is not paid pays nothing', function () {
        [$id, , , $session] = stripePending($this);

        stripeWebhook($this, $session)->assertOk();

        expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment);
    });

    it('refuses a bad signature, an unsigned request, a stale one and any request while no secret is configured', function () {
        [$id, , , $session] = stripePending($this);
        $this->stripe->pay($session);

        stripeWebhook($this, $session, 'whsec_wrong')->assertStatus(400);
        stripeWebhook($this, $session, null)->assertStatus(400);
        stripeWebhook($this, $session, 'whsec_test', at: time() - 3600)->assertStatus(400);
        config(['services.stripe.webhook_secret' => '']);
        stripeWebhook($this, $session, '')->assertStatus(400); // signed with the empty key, which an empty secret would accept

        expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment);
    });

    it('ignores other events and sessions that are not ours', function () {
        [$id, , , $session] = stripePending($this);
        $this->stripe->pay($session);

        stripeWebhook($this, $session, type: 'checkout.session.expired')->assertOk();
        stripeWebhook($this, 'cs_test_unknown')->assertOk();

        expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment);
    });

    it('answers 503 so Stripe retries when it cannot check the session', function () {
        [$id, , , $session] = stripePending($this);
        $this->stripe->pay($session);
        $this->stripe->sessions[$session]['amount_total'] = 1; // paid, but unclear

        stripeWebhook($this, $session)->assertStatus(503);
        expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment);
    });

    it('warns when a paid session belongs to an order that cannot be paid any more', function () {
        Log::spy();
        [$id, , $headers, $session] = stripePending($this);
        $this->postJson("/api/v1/orders/{$id}/cancel", [], $headers)->assertOk();

        stripeWebhook($this, $session)->assertOk();

        Log::shouldHaveReceived('warning')->withArgs(fn ($m) => str_contains($m, "order {$id} was not applied"))->once();
        expect(Order::find($id)->status)->toBe(OrderStatus::Cancelled);
    });

    it('gives one payment whichever of webhook and capture comes first', function (bool $webhookFirst) {
        [$id, $food, $headers, $session] = stripePending($this);
        $this->stripe->pay($session, 'pi_test_9');
        $capture = fn () => $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');
        $hook = fn () => stripeWebhook($this, $session)->assertOk();

        $webhookFirst ? [$hook(), $capture()] : [$capture(), $hook(), $hook()];

        expect(Payment::where('order_id', $id)->count())->toBe(1)->and(Payment::where('order_id', $id)->first()->capture_id)->toBe('pi_test_9')
            ->and($food->fresh()->stock)->toBe(3)->and(Order::find($id)->status)->toBe(OrderStatus::Paid)
            ->and($this->stripe->count('get', '/v1/checkout/sessions'))->toBe(1);
    })->with([[true], [false]]);

    it('is not behind the CSRF check and is rate limited', function () {
        $route = app('router')->getRoutes()->match(Request::create('/webhooks/stripe', 'POST'));

        expect($route->gatherMiddleware())->toContain('throttle:120,1')->and($route->excludedMiddleware())->toContain('web');
    });
});

describe('refund', function () {
    beforeEach(function () {
        actingAsAdmin(mkAdmin());
        $this->order = mkRefundable();
        $this->order->payment->update(['driver' => 'stripe', 'provider_order_id' => 'cs_test_1', 'capture_id' => 'pi_test_5']);
    });

    it('refunds the PaymentIntent through Stripe with an idempotency key, and the order becomes refunded', function () {
        app(Refunds::class)->refund($this->order, 'Food was cold');

        $call = $this->stripe->calls[0];
        expect($call['path'])->toBe('/v1/refunds')->and($call['params']['payment_intent'])->toBe('pi_test_5')
            ->and($call['headers'])->toContain("Idempotency-Key: refund-{$this->order->code}");
        $this->order->refresh();
        expect($this->order->status)->toBe(OrderStatus::Refunded)->and($this->order->payment->status)->toBe(PaymentStatus::Refunded)
            ->and($this->order->payment->refund_id)->toBe('re_test_1')->and($this->order->payment->refund_status)->toBe('COMPLETED');
    });

    it('keeps a pending refund as PENDING', function () {
        $this->stripe->refundStatus = 'pending';

        app(Refunds::class)->refund($this->order, 'Food was cold');

        expect($this->order->payment->fresh()->refund_status)->toBe('PENDING');
    });

    it('changes nothing and shows no Stripe detail when Stripe fails', function () {
        $this->stripe->refundStatus = 'fail';

        expect(fn () => app(Refunds::class)->refund($this->order, 'Food was cold'))
            ->toThrow(AccountRuleException::class, 'The payment provider could not refund this order. Nothing was changed. Try again later.');

        expect($this->order->fresh()->status)->toBe(OrderStatus::Paid)->and($this->order->payment->fresh()->refund_id)->toBeNull();
    });
});

it('never puts the Stripe key into a gateway exception', function () {
    $this->stripe->refundStatus = 'fail';
    $payment = mkRefundable()->payment;
    $result = app(PaymentGateway::class)->refund($payment, 'x');

    expect($result->ok)->toBeFalse()->and((string) $result->error)->not->toContain('sk_test');
});

it('picks the Stripe gateway for PAYMENT_DRIVER=stripe', function () {
    expect(app(PaymentGateway::class))->toBeInstanceOf(StripeGateway::class);
});

it('refuses to talk to Stripe without a key', function () {
    expect(fn () => (new StripeGateway(''))->capture(Payment::factory()->create(['provider_order_id' => 'cs_test_1'])))->toThrow(PaymentGatewayException::class);
});
