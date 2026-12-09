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

    /** Full refund of a captured payment. Failure is a result (never an exception); retrying with the same order is safe. */
    public function refund(Payment $payment, string $reason): RefundResult;
}
