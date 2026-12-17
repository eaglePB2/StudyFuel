<?php

namespace App\Http\Controllers\Payments;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Payments\PaymentGatewayException;
use App\Payments\StripeGateway;
use App\Services\OrderCapture;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Stripe\Exception\SignatureVerificationException;
use Stripe\Webhook;

/**
 * `POST /webhooks/stripe` (docs/payments/stripe.md). Public, so the signature is the only door: an unsigned,
 * badly signed or stale request is a 400, and so is every request while STRIPE_WEBHOOK_SECRET is empty (an empty
 * secret would otherwise accept anything signed with an empty key). The event is only a nudge: the order is paid
 * through the same OrderCapture path as the student's capture call, which asks Stripe itself whether the session is paid.
 */
class StripeWebhookController extends Controller
{
    private const EVENTS = ['checkout.session.completed', 'checkout.session.async_payment_succeeded'];

    public function __invoke(Request $request, StripeGateway $gateway, OrderCapture $capture): JsonResponse
    {
        $secret = (string) config('services.stripe.webhook_secret');
        if ($secret === '') {
            return response()->json(['message' => 'Webhook not configured.'], 400);
        }

        try {
            $event = Webhook::constructEvent($request->getContent(), (string) $request->header('Stripe-Signature'), $secret);
        } catch (SignatureVerificationException|\UnexpectedValueException) {
            return response()->json(['message' => 'Invalid signature.'], 400);
        }

        if (! in_array($event->type, self::EVENTS, true)) {
            return response()->json(['received' => true]);
        }

        $payment = Payment::query()->where('driver', 'stripe')->where('provider_order_id', (string) ($event->data->object->id ?? ''))->first();
        if ($payment === null) {
            return response()->json(['received' => true]); // not one of ours (or another environment's): a retry would not help
        }

        try {
            $result = $capture->capture($payment->order_id, null, $gateway);
        } catch (PaymentGatewayException $e) {
            Log::warning("Stripe webhook for payment {$payment->id} could not verify the session: {$e->getMessage()}");

            return response()->json(['message' => 'Try again.'], 503); // Stripe retries with backoff
        }
        if ($result instanceof JsonResponse && ! $this->logUnapplied($payment, $result->getData(true)['code'])) {
            return response()->json(['message' => 'Refund pending.'], 503); // charged but not refunded: Stripe retries with backoff
        }

        return response()->json(['received' => true]);
    }

    /**
     * OrderCapture already refunds a paid session of a dead order, so say what the payment row shows afterwards:
     * refunded (automatic refund), never charged (a session Stripe does not report as paid), or charged and NOT refunded
     * (the refund failed: the only case that needs a human).
     *
     * @return bool false when the student is charged and NOT refunded, so the caller answers 503 and Stripe retries
     */
    private function logUnapplied(Payment $payment, string $code): bool
    {
        $payment->refresh();
        $id = $payment->order_id;

        $adminRefunded = $payment->order->status === OrderStatus::Refunded;

        match (true) {
            $adminRefunded => Log::info("Stripe webhook: order {$id} was refunded by an admin; nothing to apply ({$code})."),
            $payment->status === PaymentStatus::Refunded => Log::info("Stripe webhook: order {$id} could not be paid any more ({$code}); the paid session was refunded automatically."),
            $payment->capture_id === null => Log::info("Stripe webhook: order {$id} not applied ({$code}); Stripe does not report the session as paid, so there is nothing to refund."),
            default => Log::warning("Stripe webhook: order {$id} not applied ({$code}) and its payment is NOT refunded (the failed refund is logged above). Refund it in the Stripe dashboard if retries keep failing."),
        };

        return $adminRefunded || $payment->status === PaymentStatus::Refunded || $payment->capture_id === null;
    }
}
