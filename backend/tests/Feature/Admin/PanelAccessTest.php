<?php

use App\Enums\Role;
use App\Models\User;
use App\Services\Admin\Accounts;
use Filament\Auth\Pages\Login;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;

it('lets only verified, active admins into the panel', function (string $who, bool $allowed) {
    $user = match ($who) {
        'admin' => mkAdmin(),
        'super admin' => mkAdmin(true),
        'invited admin' => User::factory()->admin()->unverified()->create(),
        'deactivated admin' => User::factory()->admin()->deactivated()->create(),
        'student' => User::factory()->create(),
        'partner' => mkShop()->user,
    };

    $this->actingAs($user)->get('/admin/partners')->assertStatus($allowed ? 200 : 403);
})->with([
    ['admin', true], ['super admin', true], ['invited admin', false],
    ['deactivated admin', false], ['student', false], ['partner', false],
]);

it('sends guests to the login page', function () {
    $this->get('/admin/partners')->assertRedirect('/admin/login');
    $this->get('/admin/login')->assertOk();
});

it('does not let a student or partner log in with a correct password', function (string $who) {
    $user = $who === 'student' ? User::factory()->create() : mkShop()->user;
    Filament\Facades\Filament::setCurrentPanel('admin');

    Livewire::test(Login::class)
        ->fillForm(['email' => $user->email, 'password' => 'password'])
        ->call('authenticate')
        ->assertHasErrors(['data.email']);

    $this->assertGuest();
})->with(['student', 'partner']);

it('logs an admin in and rate-limits the form to 5 attempts a minute', function () {
    $admin = mkAdmin();
    Filament\Facades\Filament::setCurrentPanel('admin');

    foreach (range(1, 5) as $_) {
        Livewire::test(Login::class)->fillForm(['email' => $admin->email, 'password' => 'wrong'])->call('authenticate');
    }
    // The 6th is refused even with the right password.
    Livewire::test(Login::class)->fillForm(['email' => $admin->email, 'password' => 'password'])->call('authenticate')->assertNotified();
    $this->assertGuest();
});

it('rejects the existing session of an admin who gets deactivated', function () {
    $admin = mkAdmin();
    $this->actingAs($admin)->get('/admin/partners')->assertOk();

    $admin->forceFill(['deactivated_at' => now()])->save();

    $this->actingAs($admin->fresh())->get('/admin/partners')->assertForbidden();
});

it('ends the database sessions of a deactivated admin', function () {
    config(['session.driver' => 'database']);
    $target = mkAdmin();
    $other = mkAdmin();
    foreach ([$target, $other] as $u) {
        DB::table('sessions')->insert(['id' => "s{$u->id}", 'user_id' => $u->id, 'payload' => '', 'last_activity' => time()]);
    }

    app(Accounts::class)->deactivate($target);

    expect(DB::table('sessions')->pluck('user_id')->all())->toBe([$other->id])
        ->and($target->fresh()->canAccessPanel(Filament\Facades\Filament::getPanel('admin')))->toBeFalse();
});

it('keeps a role on User that the panel checks', function () {
    expect(User::factory()->admin()->create()->role)->toBe(Role::Admin);
});
