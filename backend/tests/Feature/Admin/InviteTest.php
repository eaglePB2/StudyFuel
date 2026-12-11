<?php

use App\Enums\EmailCodePurpose;
use App\Enums\Role;
use App\Models\User;
use App\Notifications\EmailCodeNotification;
use App\Notifications\InviteNotification;
use App\Services\Admin\Accounts;
use App\Services\EmailCodes;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Illuminate\Testing\TestResponse;

const EXPIRED_MESSAGE = 'This link has expired. Ask an admin to send a new one.';

function acceptInvite(string $token, string $email, string $password = 'newpass123'): TestResponse
{
    return test()->post('/invite', ['token' => $token, 'email' => $email, 'password' => $password, 'password_confirmation' => $password]);
}

/**
 * The answer the user sees: the page's <main> only. The rest of the page is noise when comparing answers:
 * the CSRF token, and Livewire's auto-injected assets, whose "already injected" state can leak between
 * tests in a full run and made this comparison flaky.
 */
function answerOf(TestResponse $response): string
{
    expect(preg_match('#<main>.*</main>#s', $response->getContent(), $m))->toBe(1);

    return $m[0];
}

beforeEach(function () {
    Notification::fake();
    $this->actingAs(mkAdmin(true));
});

it('creates an Invited account with an unknown random password and queues the invite mail', function () {
    $user = app(Accounts::class)->create(Role::Admin, ['name' => 'Nora', 'email' => 'Nora@Studyfuel.test']);

    expect($user->fresh())->email->toBe('nora@studyfuel.test')->email_verified_at->toBeNull()->role->toBe(Role::Admin);
    expect(Hash::check('password', $user->password))->toBeFalse();
    Notification::assertSentToTimes($user, InviteNotification::class, 1);

    $mail = (new InviteNotification(inviteToken($user)))->toMail($user);
    expect($mail->actionUrl)->toContain('/invite/'.inviteToken($user))->toContain('email=nora%40studyfuel.test');
    expect(new InviteNotification('t'))->toBeInstanceOf(ShouldQueue::class);
});

it('serves the set-password page', function () {
    $this->get('/invite/sometoken?email=a@b.test')->assertOk()->assertSee('Set your password')->assertSee('name="password_confirmation"', false);
});

it('accepts an admin invite: sets the password, verifies the email, burns the token, redirects to the panel login', function () {
    $user = mkInvited(Role::Admin);
    app(Accounts::class)->resendInvite($user);
    $token = inviteToken($user);

    acceptInvite($token, $user->email)->assertRedirect('/admin/login');

    expect($user->fresh())->email_verified_at->not->toBeNull()
        ->and(Hash::check('newpass123', $user->fresh()->password))->toBeTrue();
    $this->assertDatabaseMissing('password_reset_tokens', ['email' => $user->email]);
});

it('accepts a partner invite and points to the app', function () {
    $user = mkInvited();
    app(Accounts::class)->resendInvite($user);

    acceptInvite(inviteToken($user), $user->email)->assertOk()->assertSee('Your account is ready. Sign in on the StudyFuel app');
    expect($user->fresh()->email_verified_at)->not->toBeNull();
});

it('applies the register password rules', function (string $password) {
    $user = mkInvited(Role::Admin);
    app(Accounts::class)->resendInvite($user);

    acceptInvite(inviteToken($user), $user->email, $password)->assertSessionHasErrors('password');
    expect($user->fresh()->email_verified_at)->toBeNull();
})->with(['short1', 'onlyletters', '12345678']);

it('rejects a reused link', function () {
    $user = mkInvited(Role::Admin);
    app(Accounts::class)->resendInvite($user);
    $token = inviteToken($user);
    acceptInvite($token, $user->email)->assertRedirect();

    acceptInvite($token, $user->email, 'another123')->assertOk()->assertSee(EXPIRED_MESSAGE);
    expect(Hash::check('another123', $user->fresh()->password))->toBeFalse();
});

it('rejects an expired link (72 hours)', function () {
    $user = mkInvited(Role::Admin);
    app(Accounts::class)->resendInvite($user);
    $token = inviteToken($user);

    $this->travel(71)->hours();
    $this->travel(2)->hours();

    acceptInvite($token, $user->email)->assertSee(EXPIRED_MESSAGE);
    expect($user->fresh()->email_verified_at)->toBeNull();
});

it('still accepts a link just inside the 72 hours', function () {
    $user = mkInvited(Role::Admin);
    app(Accounts::class)->resendInvite($user);
    $token = inviteToken($user);

    $this->travel(71)->hours();

    acceptInvite($token, $user->email)->assertRedirect('/admin/login');
});

it('invalidates the old link when the invite is resent', function () {
    $user = mkInvited(Role::Admin);
    $accounts = app(Accounts::class);
    $accounts->resendInvite($user);
    $old = inviteToken($user);
    $accounts->resendInvite($user);
    $new = inviteToken($user);

    expect($new)->not->toBe($old);
    acceptInvite($old, $user->email)->assertSee(EXPIRED_MESSAGE);
    acceptInvite($new, $user->email)->assertRedirect('/admin/login');
});

it('gives the same answer for a bad token and an unknown email', function () {
    $user = mkInvited(Role::Admin);
    app(Accounts::class)->resendInvite($user);

    $badToken = acceptInvite('wrong-token', $user->email);
    $unknown = acceptInvite(inviteToken($user), 'nobody@studyfuel.test');
    $student = acceptInvite('x', User::factory()->create()->email);

    foreach ([$badToken, $unknown, $student] as $response) {
        $response->assertOk()->assertSee(EXPIRED_MESSAGE);
    }
    expect(answerOf($unknown))->toBe(answerOf($badToken))->and(answerOf($student))->toBe(answerOf($badToken));
});

it('does a dummy hash check for an unknown email so both paths do the same work', function () {
    Hash::spy();

    acceptInvite('anything', 'nobody@studyfuel.test')->assertOk();

    Hash::shouldHaveReceived('check')->once();
});

it('does not accept a link for a deactivated account', function () {
    $user = mkInvited(Role::Admin);
    app(Accounts::class)->resendInvite($user);
    $token = inviteToken($user);
    $user->forceFill(['deactivated_at' => now()])->save();

    acceptInvite($token, $user->email)->assertSee(EXPIRED_MESSAGE);
});

it('throttles the form', function () {
    foreach (range(1, 10) as $_) {
        acceptInvite('x', 'nobody@studyfuel.test')->assertOk();
    }

    acceptInvite('x', 'nobody@studyfuel.test')->assertStatus(429);
});

it('keeps invite tokens and mobile reset codes apart', function () {
    $partner = mkInvited();
    app(Accounts::class)->resendInvite($partner);
    $token = inviteToken($partner);

    // The invite token is not a reset code of the mobile API ...
    $this->postJson('/api/v1/auth/password/reset', ['email' => $partner->email, 'code' => '123456', 'password' => 'newpass123', 'password_confirmation' => 'newpass123'])
        ->assertStatus(422);
    expect($partner->fresh()->email_verified_at)->toBeNull();

    // ... and a mobile reset code is not an invite token.
    $active = mkShop()->user;
    $code = null;
    Notification::fake();
    app(EmailCodes::class)->send($active, EmailCodePurpose::Reset);
    Notification::assertSentTo($active, EmailCodeNotification::class, function ($n) use (&$code) {
        $code = $n->code;

        return true;
    });
    acceptInvite($code, $active->email, 'hijacked123')->assertSee(EXPIRED_MESSAGE);
    expect(Hash::check('hijacked123', $active->fresh()->password))->toBeFalse();
    expect($token)->toBeString();
});
