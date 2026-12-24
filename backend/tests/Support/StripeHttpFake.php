<?php

namespace Tests\Support;

use Stripe\Exception\UnexpectedValueException;
use Stripe\HttpClient\ClientInterface;

/**
 * The Stripe SDK's HTTP layer replaced by an in-memory Stripe: no network in tests. Install it with
 * `\Stripe\ApiRequestor::setHttpClient($fake)`. It keeps sessions between calls, so create -> pay -> retrieve behaves like the real thing.
 */
class StripeHttpFake implements ClientInterface
{
    /** @var list<array{method: string, path: string, headers: array, params: array}> */
    public array $calls = [];

    /** @var array<string, array> sessions by id */
    public array $sessions = [];

    /** Status of the next refund answers; 'fail' answers HTTP 500, 'already_refunded' answers Stripe's 400 charge_already_refunded. */
    public string $refundStatus = 'succeeded';

    public function request($method, $absUrl, $headers, $params, $hasFile, $apiMode = 'v1', $maxNetworkRetries = null)
    {
        $path = parse_url($absUrl, PHP_URL_PATH);
        $this->calls[] = ['method' => $method, 'path' => $path, 'headers' => $headers, 'params' => $params];

        if ($method === 'post' && $path === '/v1/checkout/sessions') {
            return $this->ok($this->createSession($params));
        }
        if ($method === 'get' && preg_match('#^/v1/checkout/sessions/(cs_test_\d+)$#', $path, $m) && isset($this->sessions[$m[1]])) {
            return $this->ok($this->sessions[$m[1]]);
        }
        if ($method === 'post' && $path === '/v1/refunds') {
            if ($this->refundStatus === 'already_refunded') {
                return [json_encode(['error' => ['type' => 'invalid_request_error', 'code' => 'charge_already_refunded', 'message' => 'Charge ch_1 has already been refunded.']]), 400, []];
            }

            return $this->refundStatus === 'fail'
                ? [json_encode(['error' => ['type' => 'api_error', 'message' => 'boom sk_test_secret']]), 500, []]
                : $this->ok(['id' => 're_test_1', 'object' => 'refund', 'status' => $this->refundStatus, 'payment_intent' => $params['payment_intent']]);
        }

        throw new UnexpectedValueException("StripeHttpFake: no route for {$method} {$path}");
    }

    /** What the student does on Stripe's page: pays. */
    public function pay(string $sessionId, string $intent = 'pi_test_1'): void
    {
        $this->sessions[$sessionId]['payment_status'] = 'paid';
        $this->sessions[$sessionId]['status'] = 'complete';
        $this->sessions[$sessionId]['payment_intent'] = $intent;
    }

    /** Calls to one endpoint, e.g. calls('get', '/v1/checkout/sessions/cs_test_1'). */
    public function count(string $method, string $pathPrefix): int
    {
        return count(array_filter($this->calls, fn ($c) => $c['method'] === $method && str_starts_with($c['path'], $pathPrefix)));
    }

    /** The calls to POST /v1/checkout/sessions. */
    public function creates(): array
    {
        return array_values(array_filter($this->calls, fn ($c) => $c['method'] === 'post' && $c['path'] === '/v1/checkout/sessions'));
    }

    private function createSession(array $params): array
    {
        $id = 'cs_test_'.(count($this->sessions) + 1);
        $line = $params['line_items'][0]['price_data'];

        return $this->sessions[$id] = [
            'id' => $id, 'object' => 'checkout.session', 'status' => 'open', 'payment_status' => 'unpaid', 'payment_intent' => null,
            'amount_total' => $line['unit_amount'], 'currency' => $line['currency'], 'metadata' => $params['metadata'],
            'client_reference_id' => $params['client_reference_id'], 'url' => "https://checkout.stripe.com/c/pay/{$id}",
        ];
    }

    private function ok(array $body): array
    {
        return [json_encode($body), 200, []];
    }
}
