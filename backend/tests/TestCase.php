<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    /**
     * Real requests start with no resolved user; within one test the app (and the cached guard user)
     * is reused, so a second request with a different token would otherwise see the first user.
     */
    public function call(...$args)
    {
        $this->app['auth']->forgetGuards();

        return parent::call(...$args);
    }
}
