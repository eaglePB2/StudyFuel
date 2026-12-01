<?php

use App\Http\Controllers\Payments\PaymentPageController;
use App\Payments\FakeGateway;
use Illuminate\Support\Facades\Route;

// Pages the payment web view lands on (docs/api/checkout-v1.md). No session, cookies or CSRF needed.
Route::withoutMiddleware('web')->group(function () {
    Route::get('/payments/return', [PaymentPageController::class, 'returned']);
    Route::get('/payments/cancel', [PaymentPageController::class, 'cancelled']);

    if (FakeGateway::devPageEnabled()) {
        Route::get('/dev/fake-paypal/{id}', [PaymentPageController::class, 'fakePayPal'])->where('id', 'FAKE-[A-Z0-9]{12}');
    }
});
