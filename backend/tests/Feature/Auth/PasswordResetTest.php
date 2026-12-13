<?php

use App\Enums\EmailCodePurpose;
use App\Models\User;
use App\Notifications\EmailCodeNotification;
use App\Services\EmailCodes;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;

function resetBody(string $code, array $override = []): array
{
    return array_merge([
        'email' => 'aina@student.example.edu', 'code' => $code,
        'password' => 'brandnew123', 'password_confirmation' => 'brandnew123',
    ], $override);
}

beforeEach(function () {
    Notification::fake();
    $this->user = User::factory()->create(['email' => 'aina@student.example.edu']);
});

function requestResetCode(User $user): string
{
    test()->postJson(AUTH.'/password/forgot', ['email' => $user->email])->assertStatus(202);

    return sentCode($user, EmailCodePurpose::Reset);
}

it('forgot sends a reset code to an existing account', function () {
    $code = requestResetCode($this->user);

    expect($code)->toMatch('/^\d{6}$/')
        ->and(DB::table('email_codes')->where('purpose', 'reset')->value('code_hash'))->not->toBe($code);
});

it('forgot answers identically for unknown, deactivated and existing accounts, and sends only to active ones', function () {
    $deactivated = User::factory()->deactivated()->create(['email' => 'gone@student.example.edu']);

    $known = $this->postJson(AUTH.'/password/forgot', ['email' => $this->user->email]);
    $unknown = $this->postJson(AUTH.'/password/forgot', ['email' => 'ghost@student.example.edu']);
    $gone = $this->postJson(AUTH.'/password/forgot', ['email' => $deactivated->email]);

    expect($unknown->status())->toBe(202)->and($unknown->json())->toBe($known->json())->and($gone->json())->toBe($known->json());
    Notification::assertSentToTimes($this->user, EmailCodeNotification::class, 1);
    Notification::assertNotSentTo($deactivated, EmailCodeNotification::class);
    Notification::assertCount(1);
});

it('forgot validates the email field', function () {
    $this->postJson(AUTH.'/password/forgot', ['email' => 'not-an-email'])->assertUnprocessable()->assertJsonValidationErrors('email');
});

it('forgot throttles to 3 per minute per IP', function () {
    foreach (range(1, 3) as $i) {
        $this->postJson(AUTH.'/password/forgot', ['email' => 'ghost@student.example.edu'])->assertStatus(202);
    }

    $this->postJson(AUTH.'/password/forgot', ['email' => 'ghost@student.example.edu'])
        ->assertTooManyRequests()->assertJsonPath('code', 'throttled')->assertJsonStructure(['retry_after']);
});

it('reset changes the password, revokes ALL tokens and consumes the code', function () {
    bearer($this->user);
    bearer($this->user);
    $code = requestResetCode($this->user);

    $this->postJson(AUTH.'/password/reset', resetBody($code))->assertNoContent();

    expect($this->user->tokens()->count())->toBe(0)
        ->and(Hash::check('brandnew123', $this->user->fresh()->password))->toBeTrue()
        ->and(DB::table('email_codes')->count())->toBe(0);

    $this->postJson(AUTH.'/login', ['email' => $this->user->email, 'password' => 'brandnew123', 'device_name' => 'x'])->assertOk();
    $this->postJson(AUTH.'/login', ['email' => $this->user->email, 'password' => 'password', 'device_name' => 'x'])->assertUnprocessable();
    $this->postJson(AUTH.'/password/reset', resetBody($code))->assertJsonPath('code', 'invalid_code'); // single use
});

it('reset marks an unverified email as verified', function () {
    $this->user->forceFill(['email_verified_at' => null])->save();
    $code = requestResetCode($this->user);

    $this->postJson(AUTH.'/password/reset', resetBody($code))->assertNoContent();

    expect($this->user->fresh()->hasVerifiedEmail())->toBeTrue();
});

it('reset treats a wrong code, unknown email and deactivated account alike as invalid_code', function () {
    requestResetCode($this->user);
    $gone = User::factory()->deactivated()->create(['email' => 'gone@student.example.edu']);

    $this->postJson(AUTH.'/password/reset', resetBody('000000'))
        ->assertUnprocessable()->assertJsonPath('code', 'invalid_code')->assertJsonMissingPath('errors');
    $this->postJson(AUTH.'/password/reset', resetBody('000000', ['email' => 'ghost@student.example.edu']))
        ->assertJsonPath('code', 'invalid_code');
    $this->postJson(AUTH.'/password/reset', resetBody('000000', ['email' => $gone->email]))
        ->assertJsonPath('code', 'invalid_code');

    expect(Hash::check('password', $this->user->fresh()->password))->toBeTrue();
});

it('reset reports an expired code as plain invalid_code, and the code no longer works', function () {
    $code = requestResetCode($this->user);

    $this->travel(16)->minutes();

    $this->postJson(AUTH.'/password/reset', resetBody($code))->assertUnprocessable()->assertJsonPath('code', 'invalid_code'); // not code_expired: guest route never discloses
});

it('reset code is burned after 5 wrong attempts, still reported as invalid_code', function () {
    $code = requestResetCode($this->user);

    foreach (range(1, 4) as $i) {
        $this->postJson(AUTH.'/password/reset', resetBody('000000'))->assertJsonPath('code', 'invalid_code');
    }
    $this->postJson(AUTH.'/password/reset', resetBody('000000'))->assertJsonPath('code', 'invalid_code');
    $this->travel(61)->seconds(); // out of the 5/min throttle window
    $this->postJson(AUTH.'/password/reset', resetBody($code))->assertJsonPath('code', 'invalid_code');
});

it('reset cannot use a verify code', function () {
    $this->user->forceFill(['email_verified_at' => null])->save();
    $this->user->sendEmailVerificationNotification();

    $this->postJson(AUTH.'/password/reset', resetBody(sentCode($this->user, EmailCodePurpose::Verify)))
        ->assertJsonPath('code', 'invalid_code');
});

it('reset enforces the password rule and validates fields before touching the code', function () {
    $code = requestResetCode($this->user);

    $this->postJson(AUTH.'/password/reset', resetBody($code, ['password' => 'short1', 'password_confirmation' => 'short1']))
        ->assertUnprocessable()->assertJsonValidationErrors('password');
    $this->postJson(AUTH.'/password/reset', resetBody($code, ['password' => 'allletters', 'password_confirmation' => 'allletters']))
        ->assertJsonValidationErrors('password');
    $this->postJson(AUTH.'/password/reset', resetBody($code, ['password_confirmation' => 'mismatch123']))
        ->assertJsonValidationErrors('password');
    $this->postJson(AUTH.'/password/reset', [])->assertJsonValidationErrors(['email', 'code', 'password']);

    $this->postJson(AUTH.'/password/reset', resetBody($code))->assertNoContent();
});

it('reset throttles to 5 per minute per IP', function () {
    foreach (range(1, 5) as $i) {
        $this->postJson(AUTH.'/password/reset', resetBody('000000', ['email' => 'ghost@student.example.edu']))->assertUnprocessable();
    }

    $this->postJson(AUTH.'/password/reset', resetBody('000000', ['email' => 'ghost@student.example.edu']))
        ->assertTooManyRequests()->assertJsonPath('code', 'throttled')->assertJsonStructure(['retry_after']);
});

it('reset gives the same answer for a known and an unknown email through the whole attempt sequence', function () {
    requestResetCode($this->user);
    $sequence = function (string $email) {
        $out = [];
        foreach (range(1, 6) as $i) {
            test()->travel($i * 61)->seconds(); // stay under the IP throttle
            $out[] = test()->postJson(AUTH.'/password/reset', resetBody('000000', ['email' => $email]))->json();
        }

        return $out;
    };

    expect($sequence('aina@student.example.edu'))->toBe($sequence('ghost@student.example.edu'));
});

it('forgot does its work after the response, identically for every email', function () {
    $this->withoutDefer(false);
    $this->postJson(AUTH.'/password/forgot', ['email' => $this->user->email])->assertStatus(202);
    Notification::assertSentToTimes($this->user, EmailCodeNotification::class, 1);
});

it('reset runs exactly one hash check per failure kind: unknown, no row, burned, expired, wrong', function () {
    $mk = fn (string $name) => User::factory()->create(['email' => "$name@student.example.edu"]);
    $row = fn (User $u, array $over = []) => DB::table('email_codes')->insert(array_merge([
        'user_id' => $u->id, 'purpose' => 'reset', 'code_hash' => Hash::make('123456'),
        'attempts' => 0, 'expires_at' => now()->addMinutes(10), 'created_at' => now(),
    ], $over));

    $noRow = $mk('norow');
    $burned = $mk('burned');
    $expired = $mk('expired');
    $wrong = $mk('wrong');
    $row($expired, ['expires_at' => now()->subMinute()]);
    $row($wrong);

    foreach (range(1, 5) as $i) {
        app(EmailCodes::class)->consume($burned, EmailCodePurpose::Reset, '000000'); // burns the code for this IP
    }
    $checks = countHashChecks();
    foreach (['ghost', 'norow', 'burned', 'expired', 'wrong'] as $name) {
        $checks->n = 0;
        $this->postJson(AUTH.'/password/reset', resetBody('000000', ['email' => "$name@student.example.edu"]))
            ->assertJsonPath('code', 'invalid_code');
        expect($checks->n)->toBe(1, "$name should cost exactly one hash check");
    }
});

it('wrong guesses from one IP cannot burn the code for the owner on another IP', function () {
    $code = requestResetCode($this->user);
    $attacker = ['REMOTE_ADDR' => '203.0.113.9'];

    foreach (range(1, 5) as $i) {
        $this->withServerVariables($attacker)->postJson(AUTH.'/password/reset', resetBody('000000'))->assertJsonPath('code', 'invalid_code');
    }
    $this->travel(61)->seconds(); // out of the 5/min throttle: only the per-IP attempt budget is left to stop the attacker
    $this->withServerVariables($attacker)->postJson(AUTH.'/password/reset', resetBody($code))->assertJsonPath('code', 'invalid_code');

    $this->withServerVariables(['REMOTE_ADDR' => '198.51.100.7'])->postJson(AUTH.'/password/reset', resetBody($code))->assertNoContent();
});

it('a fresh code gives every IP a fresh budget', function () {
    requestResetCode($this->user);
    foreach (range(1, 5) as $i) {
        $this->postJson(AUTH.'/password/reset', resetBody('000000'))->assertJsonPath('code', 'invalid_code');
    }
    $this->travel(61)->seconds();
    $code = requestResetCode($this->user);

    $this->postJson(AUTH.'/password/reset', resetBody($code))->assertNoContent();
});
