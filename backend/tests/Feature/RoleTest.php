<?php

use App\Enums\Role;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;

it('casts the role column to the Role enum', function () {
    $user = User::factory()->create();
    $user->forceFill(['role' => Role::Merchant])->save();

    expect($user->fresh()->role)->toBe(Role::Merchant);
});

it('defaults new users to student', function () {
    $user = User::factory()->create();

    expect($user->fresh()->role)->toBe(Role::Student);
});

it('does not let role be mass-assigned', function () {
    $user = User::create([
        'name' => 'X', 'email' => 'x@studyfuel.test', 'password' => 'secret-password',
        'role' => Role::Admin->value,
    ]);

    expect($user->fresh()->role)->toBe(Role::Student);
});

it('rejects a role outside the enum at the database level', function () {
    User::factory()->create();

    // Bypass the enum cast (it would throw first) to hit the CHECK constraint directly.
    expect(fn () => DB::table('users')->update(['role' => 'superuser']))
        ->toThrow(QueryException::class);
});

it('seeds exactly one verified {role}@studyfuel.test account per role, idempotently', function () {
    config(['studyfuel.admin_demo_password' => 'demo-pass-1234']); // the admin account exists only with a password from the env
    $this->seed(DatabaseSeeder::class);
    $ids = User::whereIn('email', array_map(fn (Role $r) => "{$r->value}@studyfuel.test", Role::cases()))
        ->pluck('id', 'email')->all();
    $this->seed(DatabaseSeeder::class); // idempotent

    foreach (Role::cases() as $role) {
        $email = "{$role->value}@studyfuel.test";
        $users = User::where('email', $email)->get();
        expect($users)->toHaveCount(1)
            ->and($users->first()->id)->toBe($ids[$email]) // same row after the re-run
            ->and($users->first()->role)->toBe($role)
            ->and($users->first()->hasVerifiedEmail())->toBeTrue()
            ->and($users->first()->phone)->toMatch('/^\+601\d{8,9}$/');
    }
});
