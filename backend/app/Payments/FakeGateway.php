<?php

namespace App\Payments;

use App\Models\Order;
use App\Models\Payment;
use App\Providers\AppServiceProvider;
use Illuminate\Support\Str;

/**
 * No network. The "provider page" is the dev-only route /dev/fake-paypal/{id}; pressing Pay there sets
 * `approved` in the payment's payload, and capture succeeds only after that.
 */
class FakeGateway implements PaymentGateway
{
    /** Capture calls made through this instance (tests assert a double capture charges once). */
    public int $captureCalls = 0;

    /** Refund calls made through this instance. */
    public int $refundCalls = 0;

    /** Tests flip this to make every refund fail. */
    public static bool $failRefunds = false;

    /** Tests flip this to make every refund answer "already refunded at the provider". */
    public static bool $alreadyRefunded = false;

    /** Local/testing only: a refund of an order whose code starts with this fails (the e2e run's failure trigger). The code generator has no letter I, so a real order never matches. */
    public const FAIL_CODE_PREFIX = 'SF-FAIL';

    public function createOrder(Order $order): GatewayOrder
    {
        $id = 'DEMO-'.Str::upper(Str::random(12));

        return new GatewayOrder($id, url('/dev/fake-paypal/'.$id), ['approved' => false]);
    }

    public function capture(Payment $payment): CaptureResult
    {
        $this->captureCalls++;
        $approved = (bool) ($payment->payload['approved'] ?? false);

        return new CaptureResult($approved, ['approved' => $approved], $approved ? 'DEMO-CAP-'.Str::upper(Str::random(12)) : null);
    }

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
        $this->refundCalls++;
        $trigger = AppServiceProvider::devCommandsEnabled(app()->environment()) && str_starts_with($payment->order->code, self::FAIL_CODE_PREFIX);
        if (self::$failRefunds || $trigger) {
            return new RefundResult(false, error: 'Demo refund failure.');
        }

        if (self::$alreadyRefunded) {
            return new RefundResult(false, error: 'Already refunded.', alreadyRefunded: true);
        }

        return new RefundResult(true, 'DEMO-REF-'.Str::upper(Str::random(12)), 'COMPLETED');
    }

    /** The dev page exists only with this driver in a local/testing environment. */
    public static function devPageEnabled(): bool
    {
        return config('services.payment_driver') === 'fake' && AppServiceProvider::devCommandsEnabled(app()->environment());
    }
}
