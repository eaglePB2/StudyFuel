<?php

use App\Http\Controllers\Orders\DevAdvanceController;
use App\Http\Controllers\Payments\PaymentPageController;
use App\Payments\FakeGateway;
use App\Providers\AppServiceProvider;
use Illuminate\Support\Facades\Route;

// Pages the payment web view lands on (docs/api/checkout-v1.md). No session, cookies or CSRF needed.
Route::withoutMiddleware('web')->group(function () {
    Route::get('/payments/return', [PaymentPageController::class, 'returned']);
    Route::get('/payments/cancel', [PaymentPageController::class, 'cancelled']);

    if (AppServiceProvider::devCommandsEnabled(app()->environment())) {
        Route::post('/dev/orders/{code}/advance', DevAdvanceController::class)->where('code', 'SF-[2-9A-HJ-NP-Z]{6}');
    }

    if (FakeGateway::devPageEnabled()) {
        Route::get('/dev/fake-paypal/{id}', [PaymentPageController::class, 'fakePayPal'])->where('id', 'FAKE-[A-Z0-9]{12}');
    }
});
