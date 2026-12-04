<?php

namespace Tests;

use Illuminate\Contracts\Auth\Authenticatable;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    /** The user of the last `actingAs()` (admin panel tests, session guard). */
    private ?Authenticatable $sessionUser = null;

    /**
     * Real requests start with no resolved user; within one test the app (and the cached guard user)
     * is reused, so a second request with a different token would otherwise see the first user.
     * An explicit `actingAs()` user is put back, since forgetting the guards would drop it.
     */
    public function call(...$args)
    {
        $this->app['auth']->forgetGuards();
        $this->sessionUser && $this->app['auth']->guard()->setUser($this->sessionUser);

        return parent::call(...$args);
    }

    /** Drop the `actingAs()` user, e.g. before an API call (Sanctum would see the web session first). */
    public function signOut(): void
    {
        $this->sessionUser = null;
        $this->app['auth']->forgetGuards();
    }

    public function actingAs(Authenticatable $user, $guard = null)
    {
        $this->sessionUser = $user;

        return parent::actingAs($user, $guard);
    }
}
