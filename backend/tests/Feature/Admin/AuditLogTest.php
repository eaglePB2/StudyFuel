<?php

use App\Enums\Role;
use App\Filament\Resources\AuditLogs\Pages\ListAdminAuditLogs;
use App\Models\AdminAuditLog;
use App\Models\User;
use App\Services\Admin\Accounts;
use App\Services\Admin\Audit;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Livewire\Livewire;

beforeEach(function () {
    Notification::fake();
    $this->me = mkAdmin(true);
    actingAsAdmin($this->me);
    $this->accounts = app(Accounts::class);
});

/** @return list<string> */
function actions(): array
{
    return AdminAuditLog::orderBy('id')->pluck('action')->all();
}

it('records create, invite, update, reset, deactivate, reactivate and super admin change', function () {
    $partner = $this->accounts->create(Role::Merchant, ['name' => 'P', 'email' => 'p@stall.test'], ['name' => 'Stall P']);
    expect(actions())->toBe(['partner.created', 'shop.created', 'partner.invite_sent']);

    $this->accounts->update($partner, ['name' => 'P2'], ['name' => 'Stall P2']);
    $this->accounts->resendInvite($partner);

    $partner->forceFill(['email_verified_at' => now()])->save();
    $this->accounts->sendPasswordReset($partner);
    $this->accounts->deactivate($partner);
    $this->accounts->reactivate($partner);

    $admin = $this->accounts->create(Role::Admin, ['name' => 'A', 'email' => 'a@studyfuel.test']);
    $this->accounts->update($admin, ['is_super_admin' => true]);

    expect(actions())->toBe([
        'partner.created', 'shop.created', 'partner.invite_sent',
        'partner.updated', 'shop.updated', 'partner.invite_resent',
        'partner.password_reset_sent', 'partner.deactivated', 'shop.unlisted', 'partner.reactivated',
        'admin.created', 'admin.invite_sent', 'admin.super_admin_changed',
    ]);
});

it('stores the admin, subject, the changed fields as old and new, and the request ip', function () {
    $student = User::factory()->create(['name' => 'Old']);
    $this->accounts->deactivate($student);
    $entry = AdminAuditLog::firstOrFail();

    expect($entry)->admin_id->toBe($this->me->id)->action->toBe('student.deactivated')
        ->subject_type->toBe(User::class)->subject_id->toBe($student->id)
        ->and($entry->changes)->toHaveKey('deactivated_at')
        ->and($entry->changes['deactivated_at'][0])->toBeNull()
        ->and($entry->created_at)->not->toBeNull();
});

it('records an update with only the fields that changed', function () {
    $admin = mkAdmin();
    $this->accounts->update($admin, ['name' => $admin->name, 'is_super_admin' => false]);
    expect(AdminAuditLog::count())->toBe(0);

    $old = $admin->name;
    $this->accounts->update($admin, ['name' => 'New Name']);
    expect(AdminAuditLog::firstOrFail()->changes)->toBe(['name' => [$old, 'New Name']]);
});

it('never stores passwords, remember tokens or invite tokens', function () {
    $invited = $this->accounts->create(Role::Admin, ['name' => 'N', 'email' => 'n@studyfuel.test']);
    $token = inviteToken($invited);
    $secret = $invited->fresh()->password;
    app(Audit::class)->record('test.leak', $invited, ['password' => ['a', 'b'], 'remember_token' => ['c', 'd'], 'token' => ['e', 'f'], 'name' => ['x', 'y']]);
    $this->accounts->resendInvite($invited);

    $dump = DB::table('admin_audit_logs')->get()->toJson();
    expect($dump)->not->toContain($token)->not->toContain($secret)->not->toContain('remember_token')->not->toContain('"password"');
    expect(AdminAuditLog::where('action', 'test.leak')->firstOrFail()->changes)->toBe(['name' => ['x', 'y']]);
});

it('writes the entry in the same transaction as the change', function () {
    $student = User::factory()->create();
    // A failing audit insert (admin that does not exist) must roll the deactivation back.
    $this->actingAs((new User)->forceFill(['id' => 999999]));

    expect(fn () => $this->accounts->deactivate($student))->toThrow(QueryException::class);
    expect($student->fresh()->deactivated_at)->toBeNull();
});

it('writes nothing without a signed-in admin (the make-admin command)', function () {
    auth()->logout();

    app(Audit::class)->record('x');

    expect(AdminAuditLog::count())->toBe(0);
});

it('cannot be edited or deleted', function () {
    app(Audit::class)->record('x');
    $entry = AdminAuditLog::firstOrFail();

    expect(fn () => $entry->update(['action' => 'y']))->toThrow(LogicException::class);
    expect(fn () => $entry->delete())->toThrow(LogicException::class);
    expect(AdminAuditLog::firstOrFail()->action)->toBe('x');
});

it('lists newest first with the changes as "field: old → new", and filters', function () {
    $other = mkAdmin();
    $oldName = $other->name;
    $this->accounts->update($other, ['name' => 'Zed']);
    $this->accounts->deactivate(User::factory()->create());
    $older = AdminAuditLog::orderBy('id')->first();
    $newer = AdminAuditLog::orderByDesc('id')->first();

    Livewire::test(ListAdminAuditLogs::class)
        ->assertCanSeeTableRecords([$newer, $older], inOrder: true)
        ->assertSee('name: '.$oldName.' → Zed')
        ->assertTableColumnExists('created_at')->assertTableColumnExists('admin.name')->assertTableColumnExists('action')
        ->assertTableColumnExists('subject')->assertTableColumnExists('changes')
        ->filterTable('action', 'admin.updated')->assertCanSeeTableRecords([$older])->assertCanNotSeeTableRecords([$newer])
        ->resetTableFilters()
        ->filterTable('admin_id', $this->me->id)->assertCanSeeTableRecords([$older, $newer])
        ->resetTableFilters()
        ->filterTable('created_at', ['from' => now()->addDay()->toDateString(), 'until' => null])->assertCanNotSeeTableRecords([$older, $newer]);
});

it('links the subject while it exists', function () {
    $partner = mkShop()->user;
    $this->accounts->deactivate($partner);
    $entry = AdminAuditLog::where('action', 'partner.deactivated')->firstOrFail();

    Livewire::test(ListAdminAuditLogs::class)->assertSee("/admin/partners/{$partner->id}/edit");
    expect($entry->subject)->not->toBeNull();
});

it('filters the audit log to System entries (no admin) or to one admin', function () {
    $this->accounts->deactivate(User::factory()->create());
    app(Audit::class)->recordSystem('order.refunded_automatically');
    $byAdmin = AdminAuditLog::whereNotNull('admin_id')->firstOrFail();
    $system = AdminAuditLog::whereNull('admin_id')->firstOrFail();

    Livewire::test(ListAdminAuditLogs::class)
        ->filterTable('admin_id', 'system')->assertCanSeeTableRecords([$system])->assertCanNotSeeTableRecords([$byAdmin])
        ->resetTableFilters()
        ->filterTable('admin_id', $this->me->id)->assertCanSeeTableRecords([$byAdmin])->assertCanNotSeeTableRecords([$system]);
});

it('shows an entry with no admin as System', function () {
    app(Audit::class)->recordSystem('order.refunded_automatically', null, ['order_code' => [null, 'SF-X']]);

    Livewire::test(ListAdminAuditLogs::class)->assertSee('System')->assertSee('order.refunded_automatically');
});
