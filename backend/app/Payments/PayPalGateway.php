<?php

namespace App\Payments;

use App\Models\Order;
use App\Models\Payment;
use Closure;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * PayPal Orders v2 over REST (intent CAPTURE, MYR). `PayPal-Request-Id` is the order code, so retrying a
 * create or capture can never charge twice. Any failure that is not a clear "not approved / declined" throws.
 */
class PayPalGateway implements PaymentGateway
{
    private const NOTE_LIMIT = 255; // PayPal's cap on note_to_payer

    private const DECLINED_ISSUES = ['ORDER_NOT_APPROVED', 'INSTRUMENT_DECLINED'];

    public function __construct(
        private readonly string $mode,
        private readonly string $clientId,
        private readonly string $clientSecret,
    ) {}

    public function createOrder(Order $order): GatewayOrder
    {
        $body = [
            'intent' => 'CAPTURE',
            'purchase_units' => [[
                'reference_id' => $order->code,
                'amount' => ['currency_code' => 'MYR', 'value' => self::decimal($order->total_sen)],
            ]],
            'payment_source' => ['paypal' => ['experience_context' => [
                'return_url' => PaymentUrls::return($order),
                'cancel_url' => PaymentUrls::cancel($order),
                'user_action' => 'PAY_NOW',
            ]]],
        ];

        $response = $this->send(fn (PendingRequest $http) => $http->post('/v2/checkout/orders', $body), $order->code);
        $links = collect($response->json('links', []));
        $approve = $links->firstWhere('rel', 'payer-action') ?? $links->firstWhere('rel', 'approve');

        if (! $response->successful() || ! $response->json('id') || ! isset($approve['href'])) {
            throw new PaymentGatewayException("PayPal create order failed ({$response->status()}).");
        }

        return new GatewayOrder($response->json('id'), $approve['href'], $response->json());
    }

    public function capture(Payment $payment): CaptureResult
    {
        $id = $payment->provider_order_id;
        // The default answer is minimal (id, status, links: no capture details), so ask for the full one.
        $response = $this->send(
            fn (PendingRequest $http) => $http->withHeaders(['Prefer' => 'return=representation'])->withBody('{}', 'application/json')->post("/v2/checkout/orders/{$id}/capture"),
            $payment->order->code,
        );

        if ($response->successful()) {
            return $this->result($response->json(), $payment);
        }

        $issues = collect($response->json('details', []))->pluck('issue');
        if ($response->status() === 422 && $issues->intersect(self::DECLINED_ISSUES)->isNotEmpty()) {
            return new CaptureResult(false, $response->json());
        }
        if ($response->status() === 422 && $issues->contains('ORDER_ALREADY_CAPTURED')) {
            $existing = $this->send(fn (PendingRequest $http) => $http->get("/v2/checkout/orders/{$id}"), $payment->order->code);
            if ($existing->successful()) {
                return $this->result($existing->json(), $payment);
            }
        }

        throw new PaymentGatewayException("PayPal capture failed ({$response->status()}).");
    }

    /** PayPal's capture() is what takes the money, so a failed check before it never leaves a charge behind. */
    public function paysBeforeCapture(): bool
    {
        return false;
    }

    public function minimumAmountSen(): int
    {
        return 0;
    }

    public function refund(Payment $payment, string $reason): RefundResult
    {
        $code = $payment->order->code;
        $body = ['note_to_payer' => mb_substr($reason, 0, self::NOTE_LIMIT)]; // no amount = the whole capture

        try {
            $response = $this->send(fn (PendingRequest $http) => $http->post("/v2/payments/captures/{$payment->capture_id}/refund", $body), "refund-{$code}");
        } catch (PaymentGatewayException $e) {
            // Only the exception text (no token, secret or response body) goes to the log.
            Log::warning("PayPal refund of {$code} failed: {$e->getMessage()}");

            return new RefundResult(false, error: 'PayPal could not be reached or refused the request.');
        }

        $status = $response->json('status');
        if ($response->successful() && in_array($status, ['COMPLETED', 'PENDING'], true) && is_string($response->json('id'))) {
            return new RefundResult(true, $response->json('id'), $status);
        }

        Log::warning("PayPal refund of {$code} not accepted (HTTP {$response->status()}, status ".(is_string($status) ? $status : 'none').').');

        return new RefundResult(false, error: "PayPal answered {$response->status()}.");
    }

    /** A COMPLETED order without capture details is unknown, not declined (money may have moved): look it up, else throw. */
    private function result(array $order, Payment $payment): CaptureResult
    {
        if (($order['status'] ?? null) === 'COMPLETED' && data_get($order, 'purchase_units.0.payments.captures.0') === null) {
            $lookup = $this->send(fn (PendingRequest $http) => $http->get("/v2/checkout/orders/{$payment->provider_order_id}"), $payment->order->code);
            $order = $lookup->successful() ? $lookup->json() : [];
            if (data_get($order, 'purchase_units.0.payments.captures.0') === null) {
                throw new PaymentGatewayException('PayPal capture result is unclear.');
            }
        }

        $captured = ($order['status'] ?? null) === 'COMPLETED'
            && data_get($order, 'purchase_units.0.payments.captures.0.status') === 'COMPLETED';

        return new CaptureResult($captured, $order, $captured ? data_get($order, 'purchase_units.0.payments.captures.0.id') : null);
    }

    /** Sen as an exact decimal string: 1700 => "17.00". */
    private static function decimal(int $sen): string
    {
        return intdiv($sen, 100).'.'.str_pad((string) ($sen % 100), 2, '0', STR_PAD_LEFT);
    }

    /** Sends an authorised request; a 401 means a stale cached token, so it retries once with a fresh one. */
    private function send(Closure $request, string $requestId): Response
    {
        try {
            $response = $request($this->client($requestId));
            if ($response->status() === 401) {
                Cache::forget($this->tokenKey());
                $response = $request($this->client($requestId));
            }
        } catch (ConnectionException $e) {
            throw new PaymentGatewayException('PayPal is unreachable.', 0, $e);
        }

        if ($response->status() === 401 || $response->serverError()) {
            throw new PaymentGatewayException("PayPal answered {$response->status()}.");
        }

        return $response;
    }

    private function client(string $requestId): PendingRequest
    {
        return $this->http()->withToken($this->token())->acceptJson()->withHeaders(['PayPal-Request-Id' => $requestId]);
    }

    private function http(): PendingRequest
    {
        $host = $this->mode === 'live' ? 'api-m.paypal.com' : 'api-m.sandbox.paypal.com';

        return Http::baseUrl("https://{$host}")->timeout(10)->connectTimeout(5);
    }

    private function token(): string
    {
        return Cache::get($this->tokenKey()) ?? $this->fetchToken();
    }

    private function fetchToken(): string
    {
        $response = $this->http()->asForm()->withBasicAuth($this->clientId, $this->clientSecret)
            ->post('/v1/oauth2/token', ['grant_type' => 'client_credentials']);

        $token = $response->json('access_token');
        if (! $response->successful() || ! is_string($token)) {
            throw new PaymentGatewayException("PayPal token request failed ({$response->status()}).");
        }

        // Expire a minute early so a token is never used right at its end.
        Cache::put($this->tokenKey(), $token, max(1, (int) $response->json('expires_in', 300) - 60));

        return $token;
    }

    private function tokenKey(): string
    {
        return "paypal.token.{$this->mode}.".sha1($this->clientId);
    }
}
