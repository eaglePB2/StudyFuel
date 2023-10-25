<?php

namespace Database\Seeders;

use App\Models\Admin;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AdminsTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        //
        DB::table("admins")->truncate();

        // Admins data
        $admins = [
            [
                'id'         => 1,
                'name'       => 'Admin',
                'email'      => 'admin@admin.com',
                'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
            ]
        ];

        // Insert admin data into the 'admins' table
        Admin::insert($admins);
    }
}
