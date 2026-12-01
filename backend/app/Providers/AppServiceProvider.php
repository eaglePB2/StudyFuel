<?php

namespace App\Providers;

use App\Support\Email;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Limits from docs/api/auth-v1.md.
        RateLimiter::for('auth-login', fn (Request $r) => Limit::perMinute(5)
            ->by((Email::normalise($r->input('email')) ?? '').'|'.$r->ip())); // non-string email: IP only
        RateLimiter::for('auth-resend', fn (Request $r) => Limit::perMinute(1)->by($r->user()?->id ?? $r->ip()));
        RateLimiter::for('auth-forgot', fn (Request $r) => Limit::perMinute(3)->by($r->ip()));
        RateLimiter::for('auth-reset', fn (Request $r) => Limit::perMinute(5)->by($r->ip()));
        // docs/api/checkout-v1.md: 10 orders a minute per student.
        RateLimiter::for('orders-create', fn (Request $r) => Limit::perMinute(10)->by($r->user()?->id ?? $r->ip()));
    }
}
