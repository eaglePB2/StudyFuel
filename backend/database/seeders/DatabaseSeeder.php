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
            if ($role === Role::Admin) {
                continue; // no fixed password: seedDemoSuperAdmin() below
            }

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

        $this->seedDemoSuperAdmin();

        $this->call(BrowseDemoSeeder::class); // fictional shops; the merchant user above owns one of them
    }

    /** Local and testing only, password from ADMIN_DEMO_PASSWORD; without it the account is skipped (never a default). */
    private function seedDemoSuperAdmin(): void
    {
        if (! app()->environment(['local', 'testing'])) {
            return;
        }
        $password = config('studyfuel.admin_demo_password');
        if (! $password) {
            $this->command?->warn('ADMIN_DEMO_PASSWORD is not set: skipped admin@studyfuel.test.');

            return;
        }

        User::firstOrNew(['email' => 'admin@studyfuel.test'])->forceFill([
            'name' => 'Admin Test',
            'phone' => '+60123456783',
            'password' => $password,
            'role' => Role::Admin,
            'is_super_admin' => true,
            'email_verified_at' => now(),
        ])->save();
    }
}
