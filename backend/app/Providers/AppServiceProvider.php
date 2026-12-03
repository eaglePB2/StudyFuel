<?php

namespace App\Providers;

use App\Console\Dev\OrdersDevAdvance;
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
        // docs/api/orders-v1.md: 20 rating writes a minute per student.
        RateLimiter::for('ratings-write', fn (Request $r) => Limit::perMinute(20)->by($r->user()?->id ?? $r->ip()));

        // docs/api/profile-v1.md: per user.
        RateLimiter::for('profile-write', fn (Request $r) => Limit::perMinute(10)->by($r->user()?->id ?? $r->ip()));
        RateLimiter::for('profile-password', fn (Request $r) => Limit::perMinute(5)->by($r->user()?->id ?? $r->ip()));
        RateLimiter::for('profile-avatar', fn (Request $r) => Limit::perMinute(10)->by($r->user()?->id ?? $r->ip()));

        // docs/api/partner-orders-v1.md: per stall user.
        RateLimiter::for('partner-advance', fn (Request $r) => Limit::perMinute(60)->by($r->user()?->id ?? $r->ip()));
        RateLimiter::for('partner-handover', fn (Request $r) => Limit::perMinute(30)->by($r->user()?->id ?? $r->ip()));

        // docs/api/partner-menu-v1.md: per stall user.
        // One bucket on purpose: POST, PATCH and DELETE share the same 60/min.
        RateLimiter::for('partner-menu-write', fn (Request $r) => Limit::perMinute(60)->by($r->user()?->id ?? $r->ip()));
        RateLimiter::for('partner-menu-image', fn (Request $r) => Limit::perMinute(20)->by($r->user()?->id ?? $r->ip()));

        // docs/api/partner-store-v1.md: per stall user.
        RateLimiter::for('partner-store-write', fn (Request $r) => Limit::perMinute(30)->by($r->user()?->id ?? $r->ip()));
        RateLimiter::for('partner-store-image', fn (Request $r) => Limit::perMinute(20)->by($r->user()?->id ?? $r->ip()));

        // docs/api/partner-dashboard-v1.md: per stall user.
        RateLimiter::for('partner-export', fn (Request $r) => Limit::perMinute(10)->by($r->user()?->id ?? $r->ip()));

        if (self::devCommandsEnabled($this->app->environment())) {
            $this->commands([OrdersDevAdvance::class]);
        }
    }

    /** Stand-ins for stall actions exist only in local and testing (docs/api/orders-v1.md). */
    public static function devCommandsEnabled(string $environment): bool
    {
        return in_array($environment, ['local', 'testing'], true);
    }
}
