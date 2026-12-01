<?php

namespace App\Providers;

use App\Payments\FakeGateway;
use App\Payments\PaymentGateway;
use App\Payments\PayPalGateway;
use Illuminate\Support\ServiceProvider;
use InvalidArgumentException;

/** Picks the PaymentGateway from PAYMENT_DRIVER (config `services.payment_driver`). One instance per app. */
class PaymentServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->singleton(PaymentGateway::class, function () {
            $driver = config('services.payment_driver');

            return match ($driver) {
                'fake' => new FakeGateway,
                'paypal' => new PayPalGateway(
                    (string) config('services.paypal.mode'),
                    (string) config('services.paypal.client_id'),
                    (string) config('services.paypal.client_secret'),
                ),
                default => throw new InvalidArgumentException("Unknown PAYMENT_DRIVER [{$driver}]; use fake or paypal."),
            };
        });
    }
}
