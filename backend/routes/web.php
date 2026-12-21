<?php

use App\Http\Controllers\InviteController;
use App\Http\Controllers\MediaController;
use App\Http\Controllers\Orders\DevAdvanceController;
use App\Http\Controllers\Orders\DevForgetController;
use App\Http\Controllers\Partner\DevDemoOrderController;
use App\Http\Controllers\Payments\PaymentPageController;
use App\Http\Controllers\Payments\StripeWebhookController;
use App\Http\Controllers\Profile\AvatarController;
use App\Payments\FakeGateway;
use App\Providers\AppServiceProvider;
use Illuminate\Support\Facades\Route;

// Pages the payment web view lands on (docs/api/checkout-v1.md). No session, cookies or CSRF needed.
Route::withoutMiddleware('web')->group(function () {
    Route::get('/payments/return', [PaymentPageController::class, 'returned']);
    Route::get('/payments/cancel', [PaymentPageController::class, 'cancelled']);

    // Stripe calls this (docs/payments/stripe.md). No CSRF here: the Stripe-Signature header is checked instead.
    Route::post('/webhooks/stripe', StripeWebhookController::class)->middleware('throttle:120,1');

    // Profile photos (docs/api/profile-v1.md): the random UUID name is the access control.
    Route::get('/avatars/{file}', [AvatarController::class, 'show'])
        ->where('file', '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.jpg');

    // Food images (docs/api/partner-menu-v1.md); `dir` is allowlisted (foods, merchants).
    Route::get('/media/{dir}/{file}', MediaController::class)
        ->where('dir', 'foods|merchants')
        ->where('file', '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.jpg');

    if (AppServiceProvider::devCommandsEnabled(app()->environment())) {
        Route::post('/dev/orders/{code}/advance', DevAdvanceController::class)->where('code', 'SF-[2-9A-HJ-NP-Z]{6}');
        Route::delete('/dev/orders/{code}', DevForgetController::class)->where('code', 'SF-[2-9A-HJ-NP-Z]{6}');
        Route::post('/dev/partner/demo-order', DevDemoOrderController::class);
    }

    if (FakeGateway::devPageEnabled()) {
        Route::get('/dev/fake-paypal/{id}', [PaymentPageController::class, 'fakePayPal'])->where('id', 'FAKE-[A-Z0-9]{12}');
    }
});

// Set-password page of admin/partner invites and admin resets (docs/admin/af-p1-accounts.md). Needs the session and CSRF of the web group.
Route::get('/invite/{token}', [InviteController::class, 'show'])->name('invite.show');
Route::post('/invite', [InviteController::class, 'store'])->middleware('throttle:invite-accept');
