<?php

use App\Http\Controllers\Auth\AuthController;
use App\Http\Controllers\Auth\EmailVerificationController;
use App\Http\Controllers\Auth\PasswordResetController;
use App\Http\Controllers\HealthController;
use Illuminate\Support\Facades\Route;

Route::get('/health', HealthController::class);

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
        Route::post('/email/verify', [EmailVerificationController::class, 'verify']);
        Route::post('/email/resend', [EmailVerificationController::class, 'resend'])->middleware('throttle:auth-resend');
    });
});
