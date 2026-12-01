<?php

use App\Models\Order;
use App\Models\Payment;
use App\Payments\FakeGateway;
use App\Payments\PaymentGateway;
use App\Payments\PayPalGateway;
use App\Support\OrderCode;

it('serves plain return and cancel pages without a session', function (string $path) {
    $response = $this->get($path.'?order=1')->assertOk()->assertSee('close this page');

    expect($response->headers->getCookies())->toBe([]);
})->with(['/payments/return', '/payments/cancel']);

it('shows the fake PayPal page with Approve and Cancel links', function () {
    $payment = Payment::factory()->create();

    $this->get("/dev/fake-paypal/{$payment->provider_order_id}")
        ->assertOk()->assertSee('Approve')->assertSee('Cancel')
        ->assertSee("/dev/fake-paypal/{$payment->provider_order_id}?action=approve", false);
});

it('approving redirects to the return url and lets capture succeed', function () {
    $payment = Payment::factory()->create();

    $this->get("http://10.0.2.2:8000/dev/fake-paypal/{$payment->provider_order_id}?action=approve")
        ->assertRedirect("http://10.0.2.2:8000/payments/return?order={$payment->order_id}");

    expect(app(PaymentGateway::class)->capture($payment->fresh())->captured)->toBeTrue();
});

it('cancelling redirects to the cancel url and capture stays declined', function () {
    $payment = Payment::factory()->create();

    $this->get("/dev/fake-paypal/{$payment->provider_order_id}?action=cancel")
        ->assertRedirect(url("/payments/cancel?order={$payment->order_id}"));

    expect(app(PaymentGateway::class)->capture($payment->fresh())->captured)->toBeFalse();
});

it('404s an unknown fake payment', function () {
    $this->get('/dev/fake-paypal/FAKE-ABCDEFGHIJKL')->assertNotFound();
});

it('registers the dev page only for the fake driver in local or testing', function () {
    expect(FakeGateway::devPageEnabled())->toBeTrue(); // testing + fake

    config(['services.payment_driver' => 'paypal']);
    expect(FakeGateway::devPageEnabled())->toBeFalse();

    config(['services.payment_driver' => 'fake']);
    app()->detectEnvironment(fn () => 'production');
    expect(FakeGateway::devPageEnabled())->toBeFalse();

    app()->detectEnvironment(fn () => 'local');
    expect(FakeGateway::devPageEnabled())->toBeTrue();
});

it('binds the gateway from PAYMENT_DRIVER', function () {
    expect(app(PaymentGateway::class))->toBeInstanceOf(FakeGateway::class);

    config(['services.payment_driver' => 'paypal']);
    app()->forgetInstance(PaymentGateway::class);
    expect(app(PaymentGateway::class))->toBeInstanceOf(PayPalGateway::class);
});

it('fails clearly for an unknown driver', function () {
    config(['services.payment_driver' => 'stripe']);
    app()->forgetInstance(PaymentGateway::class);

    app(PaymentGateway::class);
})->throws(InvalidArgumentException::class, 'Unknown PAYMENT_DRIVER [stripe]');

it('generates codes of SF- plus 6 characters without 0, O, 1 or I', function () {
    foreach (range(1, 300) as $i) {
        expect(OrderCode::make())->toMatch('/^SF-[2-9A-HJ-NP-Z]{6}$/');
    }
});

it('retries on a code collision', function () {
    $taken = Order::factory()->create()->code;
    $codes = [$taken, $taken, 'SF-ABCDEF'];

    expect(OrderCode::unique(function () use (&$codes) {
        return array_shift($codes);
    }))->toBe('SF-ABCDEF');
});

it('gives up when every attempt collides', function () {
    $taken = Order::factory()->create()->code;

    OrderCode::unique(fn () => $taken);
})->throws(RuntimeException::class);
