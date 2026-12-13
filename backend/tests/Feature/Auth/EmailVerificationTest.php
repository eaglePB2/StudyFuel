<?php

use App\Enums\ApiError;
use App\Enums\EmailCodePurpose;
use App\Models\User;
use App\Notifications\EmailCodeNotification;
use App\Services\EmailCodes;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;

beforeEach(function () {
    Notification::fake();
    $this->user = User::factory()->unverified()->create();
    $this->headers = bearer($this->user);
    $this->user->sendEmailVerificationNotification();
});

it('verifies with the right code and deletes it', function () {
    $code = sentCode($this->user, EmailCodePurpose::Verify);

    $this->postJson(AUTH.'/email/verify', ['code' => $code], $this->headers)
        ->assertOk()->assertJsonPath('user.email_verified', true);

    expect($this->user->fresh()->hasVerifiedEmail())->toBeTrue()
        ->and(DB::table('email_codes')->count())->toBe(0);

    // A used code is gone; but an already-verified user is a 200 no-op, so check the service directly.
    expect(app(EmailCodes::class)->consume($this->user, EmailCodePurpose::Verify, $code))->toBe(ApiError::InvalidCode);
});

it('rejects a wrong code with invalid_code', function () {
    $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers)
        ->assertUnprocessable()->assertJsonPath('code', 'invalid_code')->assertJsonMissingPath('errors');

    expect($this->user->fresh()->hasVerifiedEmail())->toBeFalse();
});

it('requires a code field', function () {
    $this->postJson(AUTH.'/email/verify', [], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('code');
});

it('answers invalid_code when no code was ever issued', function () {
    DB::table('email_codes')->delete();

    $this->postJson(AUTH.'/email/verify', ['code' => '123456'], $this->headers)->assertJsonPath('code', 'invalid_code');
});

it('expires the code after 15 minutes', function () {
    $code = sentCode($this->user, EmailCodePurpose::Verify);

    $this->travel(14)->minutes();
    $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers)->assertJsonPath('code', 'invalid_code');

    $this->travel(2)->minutes();
    $this->postJson(AUTH.'/email/verify', ['code' => $code], $this->headers)
        ->assertUnprocessable()->assertJsonPath('code', 'code_expired');
    expect($this->user->fresh()->hasVerifiedEmail())->toBeFalse();
});

it('burns the code after 5 wrong attempts, even for the right code', function () {
    $code = sentCode($this->user, EmailCodePurpose::Verify);

    foreach (range(1, 4) as $i) {
        $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers)->assertJsonPath('code', 'invalid_code');
    }
    $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers)->assertJsonPath('code', 'too_many_attempts');
    $this->postJson(AUTH.'/email/verify', ['code' => $code], $this->headers)
        ->assertUnprocessable()->assertJsonPath('code', 'too_many_attempts');
    expect($this->user->fresh()->hasVerifiedEmail())->toBeFalse();
});

it('accepts a freshly issued code after the old one was burned', function () {
    foreach (range(1, 5) as $i) {
        $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers);
    }
    $this->postJson(AUTH.'/email/resend', [], $this->headers)->assertStatus(202);

    $this->postJson(AUTH.'/email/verify', ['code' => sentCode($this->user, EmailCodePurpose::Verify)], $this->headers)->assertOk();
});

it('is a 200 no-op when already verified', function () {
    $this->user->markEmailAsVerified();

    $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers)
        ->assertOk()->assertJsonPath('user.email_verified', true);
});

it('replaces the old code on resend: one row, old code dead', function () {
    $old = sentCode($this->user, EmailCodePurpose::Verify);
    $this->postJson(AUTH.'/email/resend', [], $this->headers)->assertStatus(202)->assertJsonStructure(['message']);
    $new = sentCode($this->user, EmailCodePurpose::Verify);

    expect(DB::table('email_codes')->count())->toBe(1);
    Notification::assertSentToTimes($this->user, EmailCodeNotification::class, 2);

    if ($old !== $new) { // 1-in-a-million collision guard
        $this->postJson(AUTH.'/email/verify', ['code' => $old], $this->headers)->assertJsonPath('code', 'invalid_code');
    }
    $this->postJson(AUTH.'/email/verify', ['code' => $new], $this->headers)->assertOk();
});

it('sends nothing on resend when already verified', function () {
    $this->user->markEmailAsVerified();
    Notification::fake(); // forget the register-time send

    $this->postJson(AUTH.'/email/resend', [], $this->headers)->assertStatus(202);

    Notification::assertNothingSent();
});

it('throttles resend to 1 per minute per user', function () {
    $this->postJson(AUTH.'/email/resend', [], $this->headers)->assertStatus(202);

    $this->postJson(AUTH.'/email/resend', [], $this->headers)
        ->assertTooManyRequests()->assertJsonPath('code', 'throttled')->assertJsonStructure(['retry_after']);

    $this->travel(61)->seconds();
    $this->postJson(AUTH.'/email/resend', [], $this->headers)->assertStatus(202);
});

it('cannot use a reset code to verify', function () {
    app(EmailCodes::class)->send($this->user, EmailCodePurpose::Reset);
    DB::table('email_codes')->where('purpose', 'verify')->delete();

    $this->postJson(AUTH.'/email/verify', ['code' => sentCode($this->user, EmailCodePurpose::Reset)], $this->headers)
        ->assertJsonPath('code', 'invalid_code');
});

it('mails a 6-digit code, never a link', function () {
    $mail = (new EmailCodeNotification(EmailCodePurpose::Verify, '048392', 15))->toMail($this->user);

    expect(implode(' ', $mail->introLines))->toContain('048392')->not->toContain('http')
        ->and($mail->actionUrl ?? null)->toBeNull();
});

it('throttles verify to 10 per minute per user', function () {
    foreach (range(1, 10) as $i) {
        $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers)->assertUnprocessable();
    }

    $this->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers)
        ->assertTooManyRequests()->assertJsonPath('code', 'throttled')->assertJsonStructure(['retry_after']);
});

it('wrong guesses from one IP cannot burn the verify code for the owner on another IP', function () {
    $code = sentCode($this->user, EmailCodePurpose::Verify);

    foreach (range(1, 5) as $i) {
        $this->withServerVariables(['REMOTE_ADDR' => '203.0.113.9'])->postJson(AUTH.'/email/verify', ['code' => '000000'], $this->headers);
    }

    $this->withServerVariables(['REMOTE_ADDR' => '198.51.100.7'])->postJson(AUTH.'/email/verify', ['code' => $code], $this->headers)->assertOk();
});
