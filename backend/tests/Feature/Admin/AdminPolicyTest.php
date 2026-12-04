<?php

use App\Filament\Resources\Admins\AdminResource;
use App\Filament\Resources\Admins\Pages\CreateAdmin;
use App\Filament\Resources\Admins\Pages\EditAdmin;
use App\Filament\Resources\Admins\Pages\ListAdmins;
use App\Models\Accounts\Admin;
use App\Models\Accounts\Partner;
use App\Models\Accounts\Student;
use App\Models\AdminAuditLog;
use Illuminate\Support\Facades\Gate;
use Livewire\Livewire;

it('keeps the Admins screens from a non-super admin, over HTTP and as direct Livewire calls', function () {
    $target = mkAdmin();
    actingAsAdmin(mkAdmin());

    $this->get('/admin/admins')->assertForbidden();
    $this->get('/admin/admins/create')->assertForbidden();
    $this->get("/admin/admins/{$target->id}/edit")->assertForbidden();

    Livewire::test(ListAdmins::class)->assertForbidden();
    Livewire::test(CreateAdmin::class)->assertForbidden();
    Livewire::test(EditAdmin::class, ['record' => $target->id])->assertForbidden();
    expect(AdminResource::canViewAny())->toBeFalse()->and(AdminResource::canCreate())->toBeFalse();
});

it('lets a super admin in', function () {
    $target = mkAdmin();
    actingAsAdmin(mkAdmin(true));

    Livewire::test(ListAdmins::class)->assertSuccessful()->assertCanSeeTableRecords([Admin::find($target->id)]);
    Livewire::test(CreateAdmin::class)->assertSuccessful();
    Livewire::test(EditAdmin::class, ['record' => $target->id])->assertSuccessful();
});

it('shows Admins in the navigation to a super admin only', function (bool $super) {
    $response = $this->actingAs(mkAdmin($super))->get('/admin/partners')->assertOk();

    $super ? $response->assertSee('/admin/admins') : $response->assertDontSee('/admin/admins');
})->with([true, false]);

it('lets every admin see partners, students and the audit log', function (string $screen) {
    $this->actingAs(mkAdmin())->get("/admin/{$screen}")->assertOk();
})->with(['partners', 'students', 'audit-log']);

it('never allows deleting an account or an audit entry', function (string $model) {
    $super = mkAdmin(true);

    foreach (['delete', 'deleteAny', 'forceDelete'] as $ability) {
        expect(Gate::forUser($super)->allows($ability, $model))->toBeFalse();
    }
})->with([Admin::class, Partner::class, Student::class, AdminAuditLog::class]);

it('has no create or edit page for students and the audit log', function (string $path) {
    $this->actingAs(mkAdmin(true))->get("/admin/{$path}")->assertNotFound();
})->with(['students/create', 'students/1/edit', 'audit-log/create', 'audit-log/1/edit']);
