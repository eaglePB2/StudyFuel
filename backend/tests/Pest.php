<?php

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

// Tests run against the real PostgreSQL `studyfuel_test` database (see phpunit.xml),
// so enum/CHECK-constraint behaviour matches production.
pest()->extend(TestCase::class)->use(RefreshDatabase::class)->in('Feature');
