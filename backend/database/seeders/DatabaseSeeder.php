<?php

namespace Database\Seeders;

use App\Enums\Role;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * One verified user per role. Dev/test values only; passwords are listed in README.md.
     * Idempotent: re-running updates the same rows.
     */
    public function run(): void
    {
        foreach (Role::cases() as $i => $role) {
            // forceFill: `role` is deliberately not mass-assignable.
            User::firstOrNew(['email' => "{$role->value}@studyfuel.test"])
                ->forceFill([
                    'name' => ucfirst($role->value).' Test',
                    'phone' => '+6012345678'.($i + 1),
                    'password' => "{$role->value}-password",
                    'role' => $role,
                    'email_verified_at' => now(),
                ])->save();
        }

        $this->call(BrowseDemoSeeder::class); // fictional shops; the merchant user above owns one of them
    }
}
