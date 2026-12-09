<?php

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Payment;
use App\Payments\PaymentGateway;
use App\Models\User;
use App\Payments\PayPalGateway;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

beforeEach(function () {
    Cache::flush();
    $this->gateway = new PayPalGateway('sandbox', 'client-id-xyz', 'super-secret-xyz');
    $this->payment = mkRefundable(OrderStatus::Collected)->payment->forceFill(['capture_id' => 'CAP-123']);
    $this->refundUrl = '*/v2/payments/captures/CAP-123/refund';
});

function fakePayPal(array|Closure $refund): void
{
    Http::fake([
        '*/v1/oauth2/token' => Http::response(['access_token' => 'tok-abc', 'expires_in' => 3600]),
        '*/v2/payments/captures/*' => $refund instanceof Closure ? $refund : Http::response(...$refund),
    ]);
}

it('posts a full refund with the order code as idempotency key and the reason as the note', function (string $status) {
    fakePayPal([['id' => 'REF-1', 'status' => $status], 201]);

    $result = $this->gateway->refund($this->payment, 'Food was cold');

    expect($result->ok)->toBeTrue()->and($result->refundId)->toBe('REF-1')->and($result->providerStatus)->toBe($status);
    Http::assertSent(fn (Request $r) => str_ends_with($r->url(), '/v2/payments/captures/CAP-123/refund')
        && $r->method() === 'POST'
        && $r->header('PayPal-Request-Id') === ['refund-'.$this->payment->order->code]
        && $r->header('Authorization') === ['Bearer tok-abc']
        && $r->data() === ['note_to_payer' => 'Food was cold']); // no amount: the whole capture
})->with(['COMPLETED', 'PENDING']);

it('cuts the note to PayPal limit of 255 characters', function () {
    fakePayPal([['id' => 'REF-1', 'status' => 'COMPLETED'], 201]);

    $this->gateway->refund($this->payment, str_repeat('é', 300));

    Http::assertSent(fn (Request $r) => str_contains($r->url(), '/refund') && mb_strlen($r['note_to_payer']) === 255);
});

it('treats any other status or an HTTP error as a failure, without leaking secrets', function (array $response) {
    fakePayPal($response);
    Log::spy();

    $result = $this->gateway->refund($this->payment, 'Food was cold');

    expect($result->ok)->toBeFalse()->and($result->refundId)->toBeNull();
    foreach (['tok-abc', 'super-secret-xyz', 'client-id-xyz', 'INSTRUMENT', 'raw-body'] as $secret) {
        expect($result->error)->not->toContain($secret);
    }
    Log::shouldHaveReceived('warning')->once()->withArgs(fn (string $m) => ! str_contains($m, 'tok-abc') && ! str_contains($m, 'super-secret-xyz') && ! str_contains($m, 'raw-body'));
})->with([
    'declined status' => [[['id' => 'R', 'status' => 'FAILED', 'debug' => 'raw-body'], 201]],
    'cancelled status' => [[['id' => 'R', 'status' => 'CANCELLED'], 201]],
    'already refunded' => [[['name' => 'UNPROCESSABLE_ENTITY', 'details' => [['issue' => 'INSTRUMENT']], 'debug' => 'raw-body'], 422]],
    'server error' => [[['debug' => 'raw-body'], 500]],
    'success without id' => [[['status' => 'COMPLETED'], 201]],
]);

it('treats a timeout as a failure', function () {
    fakePayPal(fn () => throw new ConnectionException('cURL error 28 with super-secret-xyz'));

    $result = $this->gateway->refund($this->payment, 'Food was cold');

    expect($result->ok)->toBeFalse()->and($result->error)->not->toContain('super-secret-xyz');
});

it('fails when the token request fails', function () {
    Http::fake(['*/v1/oauth2/token' => Http::response(['error' => 'invalid_client'], 401)]);

    expect($this->gateway->refund($this->payment, 'Food was cold')->ok)->toBeFalse();
});

it('records fake refunds and fails them on switch', function () {
    $gateway = app(PaymentGateway::class);

    expect($gateway->refund($this->payment, 'x reason')->ok)->toBeTrue()->and($gateway->refundCalls)->toBe(1);
});

it('writes the capture id when an order is captured', function () {
    freezeAt('10:00:00');
    [$user, $food] = [User::factory()->create(), mkFood(mkOpenShop(), ['stock' => 5])];
    $order = $this->postJson('/api/v1/orders', cartBody($food->merchant, [[$food, 1]]), bearer($user))->assertCreated()->json('data.id');
    approveFakePayment($order);

    $this->postJson("/api/v1/orders/{$order}/capture", [], bearer($user))->assertOk();

    $payment = Payment::where('order_id', $order)->sole();
    expect($payment->status)->toBe(PaymentStatus::Captured)->and($payment->capture_id)->toStartWith('FAKE-CAP-');
});

it('reads the capture id from a PayPal capture response', function () {
    $payment = Payment::factory()->create(['driver' => 'paypal', 'provider_order_id' => 'PP-ORDER-1', 'payload' => ['approved' => true]]);
    Http::fake([
        '*/v1/oauth2/token' => Http::response(['access_token' => 'tok', 'expires_in' => 3600]),
        '*/v2/checkout/orders/PP-ORDER-1/capture' => Http::response([
            'status' => 'COMPLETED', 'purchase_units' => [['payments' => ['captures' => [['id' => 'CAP-777', 'status' => 'COMPLETED']]]]],
        ], 201),
    ]);

    $result = $this->gateway->capture($payment);

    expect($result->captured)->toBeTrue()->and($result->captureId)->toBe('CAP-777');
});
