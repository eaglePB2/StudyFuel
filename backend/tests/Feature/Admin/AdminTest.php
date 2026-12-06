<?php

use App\Enums\Role;
use App\Filament\Resources\Admins\Pages\CreateAdmin;
use App\Filament\Resources\Admins\Pages\EditAdmin;
use App\Filament\Resources\Admins\Pages\ListAdmins;
use App\Models\Accounts\Admin;
use App\Models\AdminAuditLog;
use App\Models\User;
use App\Notifications\InviteNotification;
use Illuminate\Support\Facades\Notification;
use Livewire\Livewire;

beforeEach(function () {
    Notification::fake();
    $this->super = mkAdmin(true);
    actingAsAdmin($this->super);
});

it('creates an admin, optionally a super admin, and sends the invite', function () {
    Livewire::test(CreateAdmin::class)->fillForm(['name' => 'Nora', 'email' => 'nora@studyfuel.test', 'is_super_admin' => true])->call('create')->assertHasNoFormErrors();

    $nora = User::where('email', 'nora@studyfuel.test')->firstOrFail();
    expect($nora)->role->toBe(Role::Admin)->is_super_admin->toBeTrue()->email_verified_at->toBeNull();
    Notification::assertSentTo($nora, InviteNotification::class);
});

it('requires a name and a unique email across all roles', function () {
    $student = User::factory()->create();

    Livewire::test(CreateAdmin::class)->fillForm(['name' => '', 'email' => $student->email])->call('create')->assertHasFormErrors(['name' => 'required', 'email']);
    expect(User::where('role', Role::Admin)->count())->toBe(1);
});

it('lists admins with every column and filters by status', function () {
    $invited = mkAdmin(false, ['email_verified_at' => null, 'name' => 'Ivy Invited']);
    $off = mkAdmin(false, ['deactivated_at' => now()]);
    mkShop(); // a partner never shows here

    Livewire::test(ListAdmins::class)
        ->assertCountTableRecords(3)
        ->assertTableColumnExists('name')->assertTableColumnExists('email')->assertTableColumnExists('status')
        ->assertTableColumnExists('is_super_admin')->assertTableColumnExists('created_at')
        ->assertTableColumnStateSet('is_super_admin', 'Super admin', Admin::find($this->super->id))
        ->searchTable('Ivy')->assertCanSeeTableRecords([Admin::find($invited->id)])->assertCanNotSeeTableRecords([Admin::find($off->id)])
        ->searchTable($off->email)->assertCanSeeTableRecords([Admin::find($off->id)])
        ->searchTable('')
        ->filterTable('status', 'Invited')->assertCanSeeTableRecords([Admin::find($invited->id)])->assertCanNotSeeTableRecords([Admin::find($off->id)])
        ->filterTable('status', 'Deactivated')->assertCanSeeTableRecords([Admin::find($off->id)])->assertCanNotSeeTableRecords([Admin::find($invited->id)]);
});

it('shows the last active column only when sessions live in the database', function () {
    Livewire::test(ListAdmins::class)->assertTableColumnHidden('last_active_at'); // tests run on the array session driver

    config(['session.driver' => 'database']);
    Livewire::test(ListAdmins::class)->assertTableColumnVisible('last_active_at');
});

it('edits the name, the super admin flag, and the email only while Invited', function () {
    $other = mkAdmin();
    Livewire::test(EditAdmin::class, ['record' => $other->id])->fillForm(['name' => 'Renamed', 'is_super_admin' => true])->call('save')->assertHasNoFormErrors();
    expect($other->fresh())->name->toBe('Renamed')->is_super_admin->toBeTrue();
    expect(AdminAuditLog::where('action', 'admin.super_admin_changed')->firstOrFail()->changes)->toBe(['is_super_admin' => [false, true]]);

    Livewire::test(EditAdmin::class, ['record' => $other->id])->assertFormFieldDisabled('email');
    $invited = mkInvited(Role::Admin);
    Livewire::test(EditAdmin::class, ['record' => $invited->id])->assertFormFieldEnabled('email');
});

it('shows the guard message instead of demoting yourself', function () {
    mkAdmin(true);

    Livewire::test(EditAdmin::class, ['record' => $this->super->id])->fillForm(['is_super_admin' => false])->call('save')
        ->assertNotified('You cannot remove your own super admin access.');

    expect($this->super->fresh()->is_super_admin)->toBeTrue();
});

it('resends an invite, sends a reset and deactivates/reactivates through the table', function () {
    $invited = mkInvited(Role::Admin);
    $active = mkAdmin();
    $list = Livewire::test(ListAdmins::class);

    $list->callTableAction('resendInvite', Admin::find($invited->id))->assertNotified('Invite sent');
    $list->callTableAction('sendReset', Admin::find($active->id))->assertNotified('Password reset sent');
    Notification::assertSentTo(Admin::find($active->id), InviteNotification::class, fn ($n) => $n->reset === true);

    $list->callTableAction('deactivate', Admin::find($active->id))->assertNotified('Deactivated');
    expect($active->fresh()->deactivated_at)->not->toBeNull();
    $list->callTableAction('reactivate', Admin::find($active->id))->assertNotified('Reactivated');
    expect($active->fresh()->deactivated_at)->toBeNull();
});

it('hides actions that do not fit the state', function () {
    $invited = mkInvited(Role::Admin);
    $active = mkAdmin();

    Livewire::test(ListAdmins::class)
        ->assertTableActionVisible('resendInvite', Admin::find($invited->id))->assertTableActionHidden('sendReset', Admin::find($invited->id))
        ->assertTableActionHidden('resendInvite', Admin::find($active->id))->assertTableActionVisible('sendReset', Admin::find($active->id))
        ->assertTableActionHidden('reactivate', Admin::find($active->id));
});
