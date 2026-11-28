<?php

use App\Enums\EmailCodePurpose;
use App\Models\User;
use App\Notifications\EmailCodeNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

// Tests run against the real PostgreSQL `studyfuel_test` database (see phpunit.xml),
// so enum/CHECK-constraint behaviour matches production.
pest()->extend(TestCase::class)->use(RefreshDatabase::class)->in('Feature');

const AUTH = '/api/v1/auth';

/** Valid register body; override any field. */
function registerBody(array $override = []): array
{
    return array_merge([
        'name' => 'Aina Rahman',
        'email' => 'aina@student.example.edu',
        'phone' => '012-345 6789',
        'password' => 'secret123',
        'password_confirmation' => 'secret123',
        'device_name' => 'Pixel 8',
    ], $override);
}

/** The most recent 6-digit code mailed to the user for the purpose (needs Notification::fake()). */
function sentCode(User $user, EmailCodePurpose $purpose): string
{
    $code = null;
    Notification::assertSentTo($user, EmailCodeNotification::class, function ($n) use (&$code, $purpose) {
        if ($n->purpose === $purpose) {
            $code = $n->code;
        }

        return true;
    });

    return $code ?? throw new RuntimeException("No {$purpose->value} code was sent.");
}

function bearer(User $user): array
{
    return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
}
