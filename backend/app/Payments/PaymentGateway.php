<?php

namespace App\Payments;

use App\Models\Order;
use App\Models\Payment;

/** Server-side payment provider (docs/api/checkout-v1.md). Transport failures throw PaymentGatewayException. */
interface PaymentGateway
{
    /** Creates the provider's order; its return/cancel URLs come from PaymentUrls. */
    public function createOrder(Order $order): GatewayOrder;

    /** Collects the money. A student who did not approve (or a declined instrument) is a result, not an exception. */
    public function capture(Payment $payment): CaptureResult;

    /**
     * True when the student pays on the provider's page BEFORE we capture (Stripe Checkout), so a failed capture check can leave
     * money with the provider and OrderCapture must refund it. False when capture() is what moves the money (PayPal, fake).
     */
    public function paysBeforeCapture(): bool;

    /** Smallest order total (in sen) the provider can charge; 0 = no limit. Checked when the order is created. */
    public function minimumAmountSen(): int;

    /** Full refund of a captured payment. Failure is a result (never an exception); retrying with the same order is safe. */
    public function refund(Payment $payment, string $reason): RefundResult;
}
