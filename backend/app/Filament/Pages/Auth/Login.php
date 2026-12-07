<?php

namespace App\Filament\Pages\Auth;

use Filament\Auth\Pages\Login as BaseLogin;

/**
 * Filament's login page, with its 5-a-minute limiter switchable off on a local machine only.
 * Playwright signs in many times per run; the limiter made each extra sign-in a 60 s sleep.
 * Any other environment always keeps the limiter, whatever the env var says.
 */
class Login extends BaseLogin
{
    protected function rateLimit($maxAttempts, $decaySeconds = 60, $method = null, $component = null)
    {
        if (app()->environment('local') && ! config('studyfuel.admin_login_throttle')) {
            return;
        }

        parent::rateLimit($maxAttempts, $decaySeconds, $method ?? 'authenticate', $component);
    }
}
