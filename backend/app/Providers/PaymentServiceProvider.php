<?php

namespace App\Providers;

use App\Payments\FakeGateway;
use App\Payments\PaymentGateway;
use App\Payments\PaymentGatewayException;
use App\Payments\PayPalGateway;
use App\Payments\StripeGateway;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\ServiceProvider;

/** Picks the PaymentGateway from PAYMENT_DRIVER (config `services.payment_driver`). One instance per app. */
class PaymentServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // Also bound by itself: the Stripe webhook must verify a Stripe session whatever PAYMENT_DRIVER says now.
        $this->app->singleton(StripeGateway::class, fn () => new StripeGateway((string) config('services.stripe.secret')));

        $this->app->singleton(PaymentGateway::class, function () {
            $driver = config('services.payment_driver');

            // Fail closed: `fake` captures without taking money, so it only exists in local and testing.
            return match (true) {
                $driver === 'paypal' => new PayPalGateway(
                    (string) config('services.paypal.mode'),
                    (string) config('services.paypal.client_id'),
                    (string) config('services.paypal.client_secret'),
                ),
                $driver === 'stripe' => $this->app->make(StripeGateway::class),
                $driver === 'fake' && $this->app->environment(['local', 'testing']) => new FakeGateway,
                default => $this->refuse((string) $driver),
            };
        });
    }

    private function refuse(string $driver): never
    {
        $message = "Unknown or disallowed PAYMENT_DRIVER [{$driver}] in {$this->app->environment()}; use stripe or paypal (fake only in local/testing).";
        Log::error($message);

        throw new PaymentGatewayException($message);
    }
}
