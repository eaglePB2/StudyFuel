<?php

use App\Filament\Resources\Admins\Pages\ListAdmins;
use App\Models\Accounts\Admin;
use App\Models\User;
use App\Services\Admin\AccountRuleException;
use App\Services\Admin\Accounts;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;

it('refuses to deactivate yourself or remove your own super admin flag', function () {
    $me = mkAdmin(true);
    mkAdmin(true); // a second super admin, so only the self rule can fire
    $this->actingAs($me);

    expect(fn () => app(Accounts::class)->deactivate($me))->toThrow(AccountRuleException::class, 'yourself');
    expect(fn () => app(Accounts::class)->update($me, ['is_super_admin' => false]))->toThrow(AccountRuleException::class, 'own super admin');
    expect($me->fresh())->deactivated_at->toBeNull()->is_super_admin->toBeTrue();
});

it('refuses to deactivate or demote the last active super admin', function () {
    $last = mkAdmin(true);
    $plain = mkAdmin();
    $this->actingAs($plain);

    expect(fn () => app(Accounts::class)->deactivate($last))->toThrow(AccountRuleException::class, 'last active super admin');
    expect(fn () => app(Accounts::class)->update($last, ['is_super_admin' => false]))->toThrow(AccountRuleException::class, 'last active super admin');
    expect($last->fresh())->deactivated_at->toBeNull()->is_super_admin->toBeTrue();
});

it('does not count an invited or deactivated super admin as a spare', function () {
    $last = mkAdmin(true);
    mkAdmin(true, ['email_verified_at' => null]);
    mkAdmin(true, ['deactivated_at' => now()]);
    $this->actingAs(mkAdmin());

    expect(fn () => app(Accounts::class)->deactivate($last))->toThrow(AccountRuleException::class);
});

it('allows both once another super admin is active', function () {
    $a = mkAdmin(true);
    $b = mkAdmin(true);
    $this->actingAs($a);

    app(Accounts::class)->update($b, ['is_super_admin' => false]);
    expect($b->fresh()->is_super_admin)->toBeFalse();

    app(Accounts::class)->deactivate($b);
    expect($b->fresh()->deactivated_at)->not->toBeNull();
});

it('enforces the guards through the panel action too', function () {
    $me = mkAdmin(true);
    actingAsAdmin($me);

    Livewire::test(ListAdmins::class)
        ->callTableAction('deactivate', Admin::find($me->id))
        ->assertNotified('You cannot deactivate yourself.');

    expect($me->fresh()->deactivated_at)->toBeNull();
});

it('only changes the email while the account is Invited', function () {
    $this->actingAs(mkAdmin(true));
    $active = mkAdmin();

    expect(fn () => app(Accounts::class)->update($active, ['email' => 'new@studyfuel.test']))->toThrow(AccountRuleException::class);
});

it('refuses invites, resets and (re)activation in the wrong state', function () {
    $this->actingAs(mkAdmin(true));
    $accounts = app(Accounts::class);
    $active = mkAdmin();
    $invited = mkInvited();

    expect(fn () => $accounts->resendInvite($active))->toThrow(AccountRuleException::class);
    expect(fn () => $accounts->sendPasswordReset($invited))->toThrow(AccountRuleException::class);
    expect(fn () => $accounts->reactivate($active))->toThrow(AccountRuleException::class);
    expect(fn () => $accounts->sendPasswordReset(User::factory()->create()))->toThrow(AccountRuleException::class);
});

it('runs the status check and guards under the row lock, inside the transaction', function () {
    $actor = mkAdmin(true);
    $target = mkAdmin(true);
    $this->actingAs($actor);
    $base = DB::transactionLevel(); // the test itself may already sit in a transaction
    $locks = [];
    DB::listen(function ($q) use (&$locks) {
        str_contains(strtolower($q->sql), 'for update') && $locks[] = DB::transactionLevel();
    });

    app(Accounts::class)->deactivate($target);

    expect($locks)->not->toBeEmpty()->each->toBeGreaterThan($base);
});
