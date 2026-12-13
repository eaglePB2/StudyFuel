<?php

use App\Models\Order;
use App\Models\Payment;
use App\Payments\PaymentGatewayException;
use App\Payments\PayPalGateway;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

const PP_TOKEN = 'https://api-m.sandbox.paypal.com/v1/oauth2/token';
const PP_ORDERS = 'https://api-m.sandbox.paypal.com/v2/checkout/orders';

function ppGateway(string $mode = 'sandbox'): PayPalGateway
{
    Cache::flush();
    Http::preventStrayRequests();

    return new PayPalGateway($mode, 'client-id', 'client-secret');
}

function ppOrder(): Order
{
    $order = new Order(['code' => 'SF-7K3Q9P', 'total_sen' => 1700]);
    $order->id = 501;

    return $order;
}

function ppPayment(): Payment
{
    $payment = new Payment(['provider_order_id' => 'PP-1', 'amount_sen' => 1700]);
    $payment->setRelation('order', ppOrder());

    return $payment;
}

function ppToken(): array
{
    return [PP_TOKEN => Http::response(['access_token' => 'tok-1', 'expires_in' => 3600])];
}

function ppCreated(): array
{
    return [PP_ORDERS => Http::response(['id' => 'PP-1', 'status' => 'PAYER_ACTION_REQUIRED', 'links' => [
        ['rel' => 'self', 'href' => 'https://api-m.sandbox.paypal.com/v2/checkout/orders/PP-1'],
        ['rel' => 'payer-action', 'href' => 'https://www.sandbox.paypal.com/checkoutnow?token=PP-1'],
    ]], 201)];
}

function ppCompleted(): array
{
    return ['id' => 'PP-1', 'status' => 'COMPLETED', 'purchase_units' => [['payments' => ['captures' => [['status' => 'COMPLETED']]]]]];
}

it('requests a client-credentials token with basic auth and caches it', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + ppCreated());

    $gateway->createOrder(ppOrder());
    $gateway->createOrder(ppOrder());

    Http::assertSent(fn (Request $r) => $r->url() === PP_TOKEN
        && $r->hasHeader('Authorization', 'Basic '.base64_encode('client-id:client-secret'))
        && $r['grant_type'] === 'client_credentials');
    Http::assertSentCount(3); // one token request, two creates
    expect(Cache::get('paypal.token.sandbox.'.sha1('client-id')))->toBe('tok-1');
});

it('creates an MYR order with exact decimal amount, request id and return urls', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + ppCreated());

    $created = $gateway->createOrder(ppOrder());

    Http::assertSent(function (Request $r) {
        if ($r->url() !== PP_ORDERS) {
            return false;
        }
        $unit = $r['purchase_units'][0];
        $context = $r['payment_source']['paypal']['experience_context'];

        return $r->method() === 'POST'
            && $r->hasHeader('Authorization', 'Bearer tok-1')
            && $r->hasHeader('PayPal-Request-Id', 'SF-7K3Q9P')
            && $r['intent'] === 'CAPTURE'
            && $unit['reference_id'] === 'SF-7K3Q9P'
            && $unit['amount'] === ['currency_code' => 'MYR', 'value' => '17.00']
            && $context['return_url'] === url('/payments/return').'?order=501'
            && $context['cancel_url'] === url('/payments/cancel').'?order=501'
            && $context['user_action'] === 'PAY_NOW';
    });
    expect($created->providerOrderId)->toBe('PP-1')
        ->and($created->approveUrl)->toBe('https://www.sandbox.paypal.com/checkoutnow?token=PP-1');
});

it('formats sen with two decimals', function (int $sen, string $value) {
    $gateway = ppGateway();
    Http::fake(ppToken() + ppCreated());
    $order = ppOrder();
    $order->total_sen = $sen;

    $gateway->createOrder($order);

    Http::assertSent(fn (Request $r) => $r->url() === PP_ORDERS && $r['purchase_units'][0]['amount']['value'] === $value);
})->with([[5, '0.05'], [250, '2.50'], [1705, '17.05'], [100000, '1000.00']]);

it('falls back to the approve link', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS => Http::response(['id' => 'PP-1', 'links' => [['rel' => 'approve', 'href' => 'https://pp/approve']]], 201)]);

    expect($gateway->createOrder(ppOrder())->approveUrl)->toBe('https://pp/approve');
});

it('throws when create returns no approval link or an error', function (mixed $response) {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS => $response]);

    expect(fn () => $gateway->createOrder(ppOrder()))->toThrow(PaymentGatewayException::class);
})->with([
    'no link' => fn () => Http::response(['id' => 'PP-1', 'links' => []], 201),
    'bad request' => fn () => Http::response(['name' => 'INVALID_REQUEST'], 400),
]);

it('treats a COMPLETED capture as captured', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS.'/PP-1/capture' => Http::response(ppCompleted(), 201)]);

    $result = $gateway->capture(ppPayment());

    expect($result->captured)->toBeTrue()->and($result->payload['status'])->toBe('COMPLETED');
    Http::assertSent(fn (Request $r) => str_ends_with($r->url(), '/PP-1/capture')
        && $r->hasHeader('PayPal-Request-Id', 'SF-7K3Q9P')
        && $r->body() === '{}');
});

it('treats a capture that is not COMPLETED as declined', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS.'/PP-1/capture' => Http::response(['status' => 'PENDING'], 201)]);

    expect($gateway->capture(ppPayment())->captured)->toBeFalse();
});

// PayPal Orders v2 spec: capture answers a minimal body (id, status, links) unless `Prefer: return=representation` is sent.
it('asks for the full representation on capture', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS.'/PP-1/capture' => Http::response(ppCompleted(), 201)]);

    $gateway->capture(ppPayment());

    Http::assertSent(fn (Request $r) => str_ends_with($r->url(), '/PP-1/capture') && $r->hasHeader('Prefer', 'return=representation'));
});

it('looks the order up when a COMPLETED capture answer has no capture details, instead of reading declined', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [
        PP_ORDERS.'/PP-1/capture' => Http::response(['id' => 'PP-1', 'status' => 'COMPLETED', 'links' => []], 201),
        PP_ORDERS.'/PP-1' => Http::response(['id' => 'PP-1', 'status' => 'COMPLETED', 'purchase_units' => [['payments' => ['captures' => [['id' => 'CAP-1', 'status' => 'COMPLETED']]]]]], 200),
    ]);

    $result = $gateway->capture(ppPayment());

    expect($result->captured)->toBeTrue()->and($result->captureId)->toBe('CAP-1');
});

it('throws, never declines, when the capture details are missing even from the order lookup', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [
        PP_ORDERS.'/PP-1/capture' => Http::response(['id' => 'PP-1', 'status' => 'COMPLETED'], 201),
        PP_ORDERS.'/PP-1' => Http::response(['id' => 'PP-1', 'status' => 'COMPLETED'], 200),
    ]);

    expect(fn () => $gateway->capture(ppPayment()))->toThrow(PaymentGatewayException::class);
});

it('treats not-approved and declined instruments as declined', function (string $issue) {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS.'/PP-1/capture' => Http::response(['name' => 'UNPROCESSABLE_ENTITY', 'details' => [['issue' => $issue]]], 422)]);

    $result = $gateway->capture(ppPayment());

    expect($result->captured)->toBeFalse()->and($result->payload['details'][0]['issue'])->toBe($issue);
})->with(['ORDER_NOT_APPROVED', 'INSTRUMENT_DECLINED']);

it('treats an already captured order as captured', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [
        PP_ORDERS.'/PP-1/capture' => Http::response(['details' => [['issue' => 'ORDER_ALREADY_CAPTURED']]], 422),
        PP_ORDERS.'/PP-1' => Http::response(ppCompleted(), 200),
    ]);

    expect($gateway->capture(ppPayment())->captured)->toBeTrue();
});

it('throws on an unknown 422 issue', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS.'/PP-1/capture' => Http::response(['details' => [['issue' => 'SOMETHING_ELSE']]], 422)]);

    expect(fn () => $gateway->capture(ppPayment()))->toThrow(PaymentGatewayException::class);
});

it('throws on a server error', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS.'/PP-1/capture' => Http::response([], 503)]);

    expect(fn () => $gateway->capture(ppPayment()))->toThrow(PaymentGatewayException::class);
});

it('throws when PayPal cannot be reached', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS => fn () => throw new ConnectionException('timeout')]);

    expect(fn () => $gateway->createOrder(ppOrder()))->toThrow(PaymentGatewayException::class);
});

it('throws when the token request fails', function () {
    $gateway = ppGateway();
    Http::fake([PP_TOKEN => Http::response(['error' => 'invalid_client'], 401)]);

    expect(fn () => $gateway->createOrder(ppOrder()))->toThrow(PaymentGatewayException::class);
});

it('refreshes the token once on a 401 and retries', function () {
    $gateway = ppGateway();
    Http::fake([
        PP_TOKEN => Http::sequence()
            ->push(['access_token' => 'stale', 'expires_in' => 3600])
            ->push(['access_token' => 'fresh', 'expires_in' => 3600]),
        PP_ORDERS.'/PP-1/capture' => Http::sequence()->push([], 401)->push(ppCompleted(), 201),
    ]);

    $gateway->capture(ppPayment());

    Http::assertSent(fn (Request $r) => $r->hasHeader('Authorization', 'Bearer fresh'));
});

it('throws when the 401 persists after a token refresh', function () {
    $gateway = ppGateway();
    Http::fake(ppToken() + [PP_ORDERS.'/PP-1/capture' => Http::response([], 401)]);

    expect(fn () => $gateway->capture(ppPayment()))->toThrow(PaymentGatewayException::class);
});

it('talks to the live host in live mode', function () {
    $gateway = ppGateway('live');
    Http::fake([
        'https://api-m.paypal.com/v1/oauth2/token' => Http::response(['access_token' => 'live-tok', 'expires_in' => 3600]),
        'https://api-m.paypal.com/v2/checkout/orders' => Http::response(['id' => 'PP-9', 'links' => [['rel' => 'payer-action', 'href' => 'https://pp/x']]], 201),
    ]);

    expect($gateway->createOrder(ppOrder())->providerOrderId)->toBe('PP-9');
    Http::assertNotSent(fn (Request $r) => str_contains($r->url(), 'sandbox'));
});
