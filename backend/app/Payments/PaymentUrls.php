<?php

namespace App\Payments;

use App\Models\Order;

/**
 * Where the provider sends the student back to. Built on the REQUEST's host so they work from the
 * Android emulator (10.0.2.2); the app watches the web view for these URLs and never builds them itself.
 */
final class PaymentUrls
{
    public static function return(Order $order): string
    {
        return url('/payments/return').'?order='.$order->id;
    }

    public static function cancel(Order $order): string
    {
        return url('/payments/cancel').'?order='.$order->id;
    }
}
