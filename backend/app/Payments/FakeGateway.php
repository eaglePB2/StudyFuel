<?php

namespace App\Payments;

use App\Models\Order;
use App\Models\Payment;
use App\Providers\AppServiceProvider;
use Illuminate\Support\Str;

/**
 * No network. The "provider page" is the dev-only route /dev/fake-paypal/{id}; pressing Approve there sets
 * `approved` in the payment's payload, and capture succeeds only after that.
 */
class FakeGateway implements PaymentGateway
{
    /** Capture calls made through this instance (tests assert a double capture charges once). */
    public int $captureCalls = 0;

    public function createOrder(Order $order): GatewayOrder
    {
        $id = 'FAKE-'.Str::upper(Str::random(12));

        return new GatewayOrder($id, url('/dev/fake-paypal/'.$id), ['approved' => false]);
    }

    public function capture(Payment $payment): CaptureResult
    {
        $this->captureCalls++;
        $approved = (bool) ($payment->payload['approved'] ?? false);

        return new CaptureResult($approved, ['approved' => $approved]);
    }

    /** The dev page exists only with this driver in a local/testing environment. */
    public static function devPageEnabled(): bool
    {
        return config('services.payment_driver') === 'fake' && AppServiceProvider::devCommandsEnabled(app()->environment());
    }
}
