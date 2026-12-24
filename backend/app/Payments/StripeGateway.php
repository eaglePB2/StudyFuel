<?php

namespace App\Payments;

use App\Models\Order;
use App\Models\Payment;
use Illuminate\Support\Facades\Log;
use Stripe\ErrorObject;
use Stripe\Exception\ApiErrorException;
use Stripe\StripeClient;

/**
 * Stripe Checkout (the hosted page), `mode=payment`, MYR. Unlike PayPal the student pays on Stripe's page BEFORE
 * we capture, so `capture()` only confirms: it retrieves the session server-side and says "captured" when Stripe
 * reports `payment_status = paid`. The PaymentIntent id plays the part of PayPal's capture id (it is what a refund needs).
 * Idempotency keys are the order code, so a retried create or refund can never charge or refund twice.
 */
class StripeGateway implements PaymentGateway
{
    /** Stripe refuses a session that expires sooner than 30 minutes. */
    private const SESSION_MINUTES = 31;

    private ?StripeClient $client = null;

    public function __construct(private readonly string $secret) {}

    public function createOrder(Order $order): GatewayOrder
    {
        $meta = ['order_id' => (string) $order->id, 'order_code' => $order->code];

        $session = $this->call(fn (StripeClient $stripe) => $stripe->checkout->sessions->create([
            'mode' => 'payment',
            'client_reference_id' => (string) $order->id,
            'line_items' => [[
                'quantity' => 1,
                // The server's total, in sen (integer). Nothing here comes from the client.
                'price_data' => ['currency' => 'myr', 'unit_amount' => $order->total_sen, 'product_data' => ['name' => "StudyFuel order {$order->code}"]],
            ]],
            'success_url' => PaymentUrls::return($order),
            'cancel_url' => PaymentUrls::cancel($order),
            'metadata' => $meta,
            'payment_intent_data' => ['metadata' => $meta],
            'expires_at' => now()->addMinutes(self::SESSION_MINUTES)->timestamp,
        ], ['idempotency_key' => "order-{$order->code}"]));

        $id = $session->id ?? null;
        $url = $session->url ?? null;
        if (! is_string($id) || ! is_string($url) || $url === '') {
            throw new PaymentGatewayException('Stripe create session returned no id or url.');
        }

        // The stored payload never keeps the url (a link anyone can pay through) or customer details.
        return new GatewayOrder($id, $url, ['id' => $id, 'status' => $session->status ?? null, 'payment_status' => $session->payment_status ?? null]);
    }

    public function capture(Payment $payment): CaptureResult
    {
        $session = $this->call(fn (StripeClient $stripe) => $stripe->checkout->sessions->retrieve($payment->provider_order_id))->toArray();

        $summary = array_intersect_key($session, array_flip(['id', 'status', 'payment_status', 'payment_intent', 'amount_total', 'currency']));
        if (($session['payment_status'] ?? null) !== 'paid') {
            return new CaptureResult(false, $summary); // open, expired or an async method still settling: not paid (yet)
        }

        // Money has moved, so anything that does not add up is unknown, never "declined": throw and let a retry look again.
        $intent = $session['payment_intent'] ?? null;
        $intent = is_array($intent) ? ($intent['id'] ?? null) : $intent;
        $matches = ($session['amount_total'] ?? null) === $payment->amount_sen
            && strtolower((string) ($session['currency'] ?? '')) === 'myr'
            && ($session['metadata']['order_id'] ?? null) === (string) $payment->order_id;
        if (! is_string($intent) || $intent === '' || ! $matches) {
            throw new PaymentGatewayException('Stripe session is paid but does not match the order.');
        }

        return new CaptureResult(true, $summary, $intent);
    }

    public function paysBeforeCapture(): bool
    {
        return true;
    }

    /** Stripe's minimum charge for MYR is 2.00 (https://docs.stripe.com/currencies#minimum-and-maximum-charge-amounts); config so a settlement-currency change needs no code. */
    public function minimumAmountSen(): int
    {
        return (int) config('services.stripe.min_amount_sen');
    }

    public function refund(Payment $payment, string $reason): RefundResult
    {
        $code = $payment->order->code;

        try {
            // The admin's reason stays in our own audit log: a different text on retry would clash with the idempotency key.
            $refund = $this->call(fn (StripeClient $stripe) => $stripe->refunds->create(
                ['payment_intent' => $payment->capture_id, 'reason' => 'requested_by_customer', 'metadata' => ['order_code' => $code]],
                ['idempotency_key' => "refund-{$code}"],
            ));
        } catch (PaymentGatewayException $e) {
            // Stripe's own code (https://docs.stripe.com/error-codes): staff refunded it in the dashboard, or our key expired after a crash.
            $prev = $e->getPrevious();
            if ($prev instanceof ApiErrorException && $prev->getStripeCode() === ErrorObject::CODE_CHARGE_ALREADY_REFUNDED) {
                return new RefundResult(false, error: 'Stripe says this payment is already refunded.', alreadyRefunded: true);
            }
            Log::warning("Stripe refund of {$code} failed: {$e->getMessage()}");

            return new RefundResult(false, error: 'Stripe could not be reached or refused the request.');
        }

        $status = match ($refund->status ?? null) {
            'succeeded' => 'COMPLETED',
            'pending' => 'PENDING',
            default => null,
        };
        if ($status !== null && is_string($refund->id ?? null)) {
            return new RefundResult(true, $refund->id, $status);
        }

        Log::warning("Stripe refund of {$code} not accepted (status ".(is_string($refund->status ?? null) ? $refund->status : 'none').').');

        return new RefundResult(false, error: 'Stripe did not accept the refund.');
    }

    /** Runs a Stripe call; any API or transport failure becomes a PaymentGatewayException with no key, body or message of Stripe's in it. */
    private function call(callable $request): mixed
    {
        if ($this->secret === '') {
            throw new PaymentGatewayException('STRIPE_SECRET is not set.');
        }

        try {
            return $request($this->client ??= new StripeClient(['api_key' => $this->secret, 'max_network_retries' => 1]));
        } catch (ApiErrorException $e) {
            throw new PaymentGatewayException('Stripe answered '.($e->getHttpStatus() ?? 'no response').'.', 0, $e);
        }
    }
}
