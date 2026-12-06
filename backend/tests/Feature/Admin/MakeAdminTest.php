<?php

use App\Enums\EmailCodePurpose;
use App\Enums\Role;
use App\Models\User;
use App\Notifications\EmailCodeNotification;
use App\Notifications\InviteNotification;
use App\Services\Admin\Accounts;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;

beforeEach(fn () => Notification::fake());

it('creates an Invited super admin and prints only the confirmation', function () {
    $this->artisan('studyfuel:make-admin', ['email' => 'Boss@Studyfuel.test', 'name' => 'The Boss'])
        ->expectsOutput('Invite sent to boss@studyfuel.test')->assertSuccessful();

    $boss = User::where('email', 'boss@studyfuel.test')->firstOrFail();
    expect($boss)->role->toBe(Role::Admin)->is_super_admin->toBeTrue()->email_verified_at->toBeNull();
    Notification::assertSentToTimes($boss, InviteNotification::class, 1);
});

it('is idempotent: running again resends the invite, with no second account and a fresh link', function () {
    $this->artisan('studyfuel:make-admin', ['email' => 'boss@studyfuel.test', 'name' => 'The Boss']);
    $first = inviteToken(User::firstWhere('email', 'boss@studyfuel.test'));
    $this->artisan('studyfuel:make-admin', ['email' => 'boss@studyfuel.test', 'name' => 'The Boss'])->expectsOutput('Invite sent to boss@studyfuel.test');

    expect(User::where('email', 'boss@studyfuel.test')->count())->toBe(1);
    $boss = User::firstWhere('email', 'boss@studyfuel.test');
    Notification::assertSentToTimes($boss, InviteNotification::class, 2);
    expect(inviteToken($boss))->not->toBe($first);
});

it('never prints a token', function () {
    $this->artisan('studyfuel:make-admin', ['email' => 'boss@studyfuel.test', 'name' => 'B'])->assertSuccessful();

    // The token only exists in the mail; the command output must not contain it.
    $sent = Notification::sent(User::firstWhere('email', 'boss@studyfuel.test'), InviteNotification::class)->first();
    $token = $sent->token;
    expect($token)->toBeString()->not->toBeEmpty();
    $this->artisan('studyfuel:make-admin', ['email' => 'boss@studyfuel.test', 'name' => 'B'])->doesntExpectOutputToContain($token);
});

it('promotes an existing active admin without a new invite, and says so', function () {
    $admin = mkAdmin();

    $this->artisan('studyfuel:make-admin', ['email' => $admin->email, 'name' => 'ignored'])
        ->doesntExpectOutputToContain('Invite sent')->expectsOutputToContain('no invite sent')->assertSuccessful();

    expect($admin->fresh())->is_super_admin->toBeTrue()->name->toBe($admin->name);
    Notification::assertNothingSent();
});

it('refuses an email that belongs to a student or a partner', function (string $who) {
    $user = $who === 'student' ? User::factory()->create() : mkShop()->user;

    $this->artisan('studyfuel:make-admin', ['email' => $user->email, 'name' => 'X'])->assertFailed();

    expect($user->fresh())->role->not->toBe(Role::Admin)->is_super_admin->toBeFalse();
    Notification::assertNothingSent();
})->with(['student', 'partner']);

it('seeds the demo super admin from ADMIN_DEMO_PASSWORD only', function () {
    config(['studyfuel.admin_demo_password' => 'demo-pass-1234']);

    $this->seed(DatabaseSeeder::class);

    $admin = User::firstWhere('email', 'admin@studyfuel.test');
    expect($admin)->role->toBe(Role::Admin)->is_super_admin->toBeTrue()->and($admin->hasVerifiedEmail())->toBeTrue()
        ->and(Hash::check('demo-pass-1234', $admin->password))->toBeTrue();
});

it('skips the demo super admin with a warning when ADMIN_DEMO_PASSWORD is unset, with no default password', function () {
    config(['studyfuel.admin_demo_password' => null]);

    $this->artisan('db:seed', ['--class' => DatabaseSeeder::class])->expectsOutputToContain('ADMIN_DEMO_PASSWORD is not set')->assertSuccessful();

    expect(User::where('email', 'admin@studyfuel.test')->exists())->toBeFalse()
        ->and(User::where('role', Role::Admin)->count())->toBe(0);
});

it('does not seed the demo super admin outside local and testing', function () {
    config(['studyfuel.admin_demo_password' => 'demo-pass-1234']);
    app()->detectEnvironment(fn () => 'production');

    (new DatabaseSeeder)->run();

    expect(User::where('email', 'admin@studyfuel.test')->exists())->toBeFalse();
});

it('sends a partner the app\'s own reset code and an admin an invite-page link', function () {
    $this->actingAs(mkAdmin(true));
    $partner = mkShop()->user;
    $admin = mkAdmin();

    app(Accounts::class)->sendPasswordReset($partner);
    app(Accounts::class)->sendPasswordReset($admin);

    Notification::assertSentTo($partner, EmailCodeNotification::class, fn ($n) => $n->purpose === EmailCodePurpose::Reset);
    Notification::assertNotSentTo($partner, InviteNotification::class);
    Notification::assertSentTo($admin, InviteNotification::class, fn ($n) => $n->reset);
    Notification::assertNotSentTo($admin, EmailCodeNotification::class);
});
