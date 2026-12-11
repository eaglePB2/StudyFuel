<?php

use App\Http\Controllers\Auth\AuthController;
use App\Http\Controllers\Auth\EmailVerificationController;
use App\Http\Controllers\Auth\PasswordResetController;
use App\Http\Controllers\Browse\FoodController;
use App\Http\Controllers\Browse\MerchantController;
use App\Http\Controllers\Browse\ReviewController;
use App\Http\Controllers\Browse\TagController;
use App\Http\Controllers\Checkout\CheckoutController;
use App\Http\Controllers\Checkout\OrderController;
use App\Http\Controllers\FaqController;
use App\Http\Controllers\HealthController;
use App\Http\Controllers\Orders\RatingController;
use App\Http\Controllers\Partner\PartnerDashboardController;
use App\Http\Controllers\Partner\PartnerFoodController;
use App\Http\Controllers\Partner\PartnerOrderController;
use App\Http\Controllers\Partner\PartnerStoreController;
use App\Http\Controllers\Partner\PartnerTagController;
use App\Http\Controllers\Profile\AvatarController;
use App\Http\Controllers\Profile\ProfileController;
use Illuminate\Support\Facades\Route;

Route::get('/health', HealthController::class);

// FAQ API v1: docs/api/faq-v1.md. Public, no auth.
Route::get('/v1/faq', FaqController::class)->middleware('throttle:60,1');

// Auth API v1: docs/api/auth-v1.md
Route::prefix('v1/auth')->group(function () {
    // Unauthenticated endpoints. No `guest` middleware: a client holding a stale token must still reach them.
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:auth-login');
    Route::post('/password/forgot', [PasswordResetController::class, 'forgot'])->middleware('throttle:auth-forgot');
    Route::post('/password/reset', [PasswordResetController::class, 'reset'])->middleware('throttle:auth-reset');

    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/me', [AuthController::class, 'me']);
        Route::post('/email/verify', [EmailVerificationController::class, 'verify'])->middleware('throttle:auth-verify');
        Route::post('/email/resend', [EmailVerificationController::class, 'resend'])->middleware('throttle:auth-resend');
    });
});

// Browse API v1: docs/api/browse-v1.md. Read-only; any role. Ids are digits only (and short enough for bigint).
Route::prefix('v1')->middleware(['auth:sanctum', 'active', 'verified'])->group(function () {
    Route::get('/merchants', [MerchantController::class, 'index']);
    Route::get('/merchants/{id}', [MerchantController::class, 'show'])->where('id', '[0-9]{1,18}');
    Route::get('/foods', [FoodController::class, 'index']);
    Route::get('/foods/{id}', [FoodController::class, 'show'])->where('id', '[0-9]{1,18}');
    Route::get('/tags/popular', [TagController::class, 'popular']);
    Route::get('/foods/{id}/reviews', [ReviewController::class, 'index'])->where('id', '[0-9]{1,18}');
});

// Checkout + Orders API v1: docs/api/checkout-v1.md, orders-v1.md. Students only; another student's order is 404.
Route::prefix('v1')->middleware(['auth:sanctum', 'active', 'verified', 'student'])->group(function () {
    Route::post('/checkout/quote', [CheckoutController::class, 'quote']);
    Route::get('/orders', [OrderController::class, 'index']);
    Route::post('/orders', [OrderController::class, 'store'])->middleware('throttle:orders-create');
    Route::get('/orders/{id}', [OrderController::class, 'show'])->where('id', '[0-9]{1,18}');
    Route::post('/orders/{id}/capture', [OrderController::class, 'capture'])->where('id', '[0-9]{1,18}');
    Route::post('/orders/{id}/cancel', [OrderController::class, 'cancel'])->where('id', '[0-9]{1,18}');
    // Ratings: docs/api/orders-v1.md.
    Route::put('/order-items/{id}/rating', [RatingController::class, 'update'])->where('id', '[0-9]{1,18}')->middleware('throttle:ratings-write');
});

// Partner Orders API v1: docs/api/partner-orders-v1.md. Merchants with a shop only; another shop's order is 404.
Route::prefix('v1/partner')->middleware(['auth:sanctum', 'active', 'verified', 'merchant'])->group(function () {
    Route::get('/orders', [PartnerOrderController::class, 'index']);
    Route::get('/orders/{id}', [PartnerOrderController::class, 'show'])->where('id', '[0-9]{1,18}');
    Route::post('/orders/{id}/advance', [PartnerOrderController::class, 'advance'])->where('id', '[0-9]{1,18}')->middleware('throttle:partner-advance');
    Route::post('/handover', [PartnerOrderController::class, 'handover'])->middleware('throttle:partner-handover');

    // Partner Menu API v1: docs/api/partner-menu-v1.md.
    Route::get('/foods', [PartnerFoodController::class, 'index']);
    Route::post('/foods', [PartnerFoodController::class, 'store'])->middleware('throttle:partner-menu-write');
    Route::get('/foods/{id}', [PartnerFoodController::class, 'show'])->where('id', '[0-9]{1,18}');
    Route::patch('/foods/{id}', [PartnerFoodController::class, 'update'])->where('id', '[0-9]{1,18}')->middleware('throttle:partner-menu-write');
    Route::delete('/foods/{id}', [PartnerFoodController::class, 'destroy'])->where('id', '[0-9]{1,18}')->middleware('throttle:partner-menu-write');
    Route::post('/foods/{id}/image', [PartnerFoodController::class, 'storeImage'])->where('id', '[0-9]{1,18}')->middleware('throttle:partner-menu-image');
    Route::delete('/foods/{id}/image', [PartnerFoodController::class, 'destroyImage'])->where('id', '[0-9]{1,18}');
    Route::get('/tags', PartnerTagController::class);

    // Partner Store API v1: docs/api/partner-store-v1.md. Always the caller's own shop.
    Route::get('/store', [PartnerStoreController::class, 'show']);
    Route::patch('/store', [PartnerStoreController::class, 'update'])->middleware('throttle:partner-store-write');
    Route::put('/store/hours', [PartnerStoreController::class, 'updateHours'])->middleware('throttle:partner-store-write');
    Route::post('/store/image', [PartnerStoreController::class, 'storeImage'])->middleware('throttle:partner-store-image');
    Route::delete('/store/image', [PartnerStoreController::class, 'destroyImage']);
    Route::post('/store/pause', [PartnerStoreController::class, 'pause'])->middleware('throttle:partner-store-write');
    Route::delete('/store/pause', [PartnerStoreController::class, 'resume']);

    // Partner Dashboard API v1: docs/api/partner-dashboard-v1.md.
    Route::get('/dashboard', [PartnerDashboardController::class, 'show']);
    Route::get('/dashboard/export', [PartnerDashboardController::class, 'export'])->middleware('throttle:partner-export');
    Route::get('/reviews', [PartnerDashboardController::class, 'reviews']);
});

// Profile API v1: docs/api/profile-v1.md. Any role, no verified email needed; only stats is student-only.
Route::prefix('v1/me')->middleware(['auth:sanctum', 'active'])->group(function () {
    Route::patch('/', [ProfileController::class, 'update'])->middleware('throttle:profile-write');
    Route::put('/password', [ProfileController::class, 'password'])->middleware('throttle:profile-password');
    Route::post('/avatar', [AvatarController::class, 'store'])->middleware('throttle:profile-avatar');
    Route::delete('/avatar', [AvatarController::class, 'destroy']);
    Route::get('/stats', [ProfileController::class, 'stats'])->middleware('student');
});
