<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;

class AdminsTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
                // admin data
                $admin = [
                    [
                        'id'         => 1,
                        'name'       => 'admin',
                        'phone'      => '0123456789',
                        'email'      => 'admin@admin.com',
                        'role_id'    => 1, //for administrator role (superadmin)
                        // 'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
                        'password'   => Hash::make('password') // password
                    ],
                    [
                        'id'         => 2,
                        'name'       => 'admin',
                        'phone'      => '019876543',
                        'email'      => '1211205959@student.mmu.edu.my',
                        'role_id'    => 2, //for admin role (staff)
                        // 'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
                        'password'   => Hash::make('password') // password
                    ]
                ];

                // Insert admin data into the 'admin' table
                DB::table('admins')->insert($admin);
    }
}
