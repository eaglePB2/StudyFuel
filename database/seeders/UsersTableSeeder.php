<?php

namespace Database\Seeders;

use App\Models\user;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class UsersTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        // users data
        $users = [
            [
                'id'         => 1,
                'name'       => 'admin',
                'phone'      => '0123456789',
                'email'      => 'admin@admin.com',
                'role_id'    => 1, //for administrator role (superadmin)
                'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
            ]
        ];

        // Insert user data into the 'users' table
        DB::table('users')->insert($users);
    }
}
