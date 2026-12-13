<?php

use App\Enums\OrderStatus;
use App\Filament\Resources\Students\Pages\ListStudents;
use App\Filament\Resources\Students\Pages\ViewStudent;
use App\Models\Accounts\Student;
use App\Models\AdminAuditLog;
use App\Models\User;
use App\Services\Admin\AccountRuleException;
use App\Services\Admin\Accounts;
use Livewire\Livewire;

beforeEach(fn () => actingAsAdmin(mkAdmin()));

it('deactivates a student, revokes the tokens and the API answers account_deactivated', function () {
    $student = User::factory()->create();
    $headers = bearer($student);

    Livewire::test(ListStudents::class)->callTableAction('deactivate', Student::find($student->id))->assertNotified('Deactivated');

    expect($student->fresh()->deactivated_at)->not->toBeNull()->and($student->tokens()->count())->toBe(0);
    $this->signOut();
    $this->withHeaders($headers)->getJson('/api/v1/auth/me')->assertUnauthorized();
    expect(AdminAuditLog::where('action', 'student.deactivated')->count())->toBe(1);

    // Signing in again hits the existing deactivated-account rule.
    $this->postJson('/api/v1/auth/login', ['email' => $student->email, 'password' => 'password', 'device_name' => 'x'])
        ->assertForbidden()->assertJsonPath('code', 'account_deactivated');
});

it('reactivates a student', function () {
    $student = User::factory()->deactivated()->create();

    Livewire::test(ListStudents::class)->callTableAction('reactivate', Student::find($student->id))->assertNotified('Reactivated');

    expect($student->fresh()->deactivated_at)->toBeNull();
});

it('offers students no invite or reset action', function () {
    $student = User::factory()->unverified()->create();

    Livewire::test(ListStudents::class)
        ->assertTableActionDoesNotExist('resendInvite')->assertTableActionDoesNotExist('sendReset')
        ->assertTableActionExists('deactivate', record: Student::find($student->id));
});

it('lists only students with every column, search and filter', function () {
    $verified = User::factory()->create(['name' => 'Aina Rahman', 'phone' => '+60111111111']);
    $unverified = User::factory()->unverified()->create(['name' => 'Ben Tan', 'phone' => '+60122222222']);
    $off = User::factory()->deactivated()->create();
    mkShop(); // a partner: not a student
    mkOrder($verified, OrderStatus::Collected);
    mkOrder($verified, OrderStatus::Paid);

    Livewire::test(ListStudents::class)
        ->assertCountTableRecords(3)
        ->assertTableColumnExists('name')->assertTableColumnExists('email')->assertTableColumnExists('phone')->assertTableColumnExists('verified')
        ->assertTableColumnExists('status')->assertTableColumnExists('collected_orders_count')->assertTableColumnExists('created_at')
        ->assertTableColumnStateSet('collected_orders_count', 1, Student::find($verified->id))
        ->searchTable('Aina')->assertCanSeeTableRecords([Student::find($verified->id)])->assertCanNotSeeTableRecords([Student::find($unverified->id)])
        ->searchTable('+60122222222')->assertCanSeeTableRecords([Student::find($unverified->id)])
        ->searchTable($off->email)->assertCanSeeTableRecords([Student::find($off->id)])
        ->searchTable('')
        ->filterTable('verified', false)->assertCanSeeTableRecords([Student::find($unverified->id)])->assertCanNotSeeTableRecords([Student::find($verified->id)])
        ->resetTableFilters()
        ->filterTable('status', 'Deactivated')->assertCanSeeTableRecords([Student::find($off->id)])->assertCanNotSeeTableRecords([Student::find($verified->id)]);
});

it('counts a refunded order in the collected count only when it was picked up first', function () {
    $student = User::factory()->create();
    $food = mkFood(mkShop());
    mkOrder($student, OrderStatus::Collected, [], $food);
    mkOrder($student, OrderStatus::Refunded, ['collected_at' => now()], $food);
    mkOrder($student, OrderStatus::Refunded, ['collected_at' => null], $food);
    foreach ([OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready] as $s) {
        mkOrder($student, $s, [], $food);
    }

    Livewire::test(ListStudents::class)->assertTableColumnStateSet('collected_orders_count', 2, Student::find($student->id));
});

it('shows the 10 most recent orders of a student, read-only', function () {
    $student = User::factory()->create();
    $orders = collect(range(1, 12))->map(fn () => mkOrder($student));

    $view = Livewire::test(ViewStudent::class, ['record' => $student->id])->assertSuccessful();

    foreach ($orders->slice(2) as $order) {
        $view->assertSee($order->code);
    }
    foreach ($orders->take(2) as $order) {
        $view->assertDontSee($order->code);
    }
    $view->assertSee($student->email)->assertSee($student->phone);
});

it('refuses to deactivate a student that is already deactivated', function () {
    $student = User::factory()->deactivated()->create();

    expect(fn () => app(Accounts::class)->deactivate($student))->toThrow(AccountRuleException::class);
});
