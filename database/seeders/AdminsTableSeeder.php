<?php

namespace Database\Seeders;

use App\Models\Admin;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\File;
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
                        'name'       => 'SuperAdmin',
                        'phone'      => '0123456789',
                        'email'      => 'admin@admin.com',
                        'role_id'    => 1, //for administrator role (superadmin)
                        // 'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
                        'password'   => Hash::make('password'), // password
                    ],
                    [
                        'id'         => 2,
                        'name'       => 'Jiasheng',
                        'phone'      => '0198765432',
                        'email'      => '1211205959@student.mmu.edu.my',
                        'role_id'    => 2, //for admin role (staff)
                        // 'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
                        'password'   => Hash::make('password'), // password
                    ],
                    [
                        'id'         => 3,
                        'name'       => 'GuanShao',
                        'phone'      => '0198765443',
                        'email'      => '1211205341@student.mmu.edu.my',
                        'role_id'    => 2, //for admin role (staff)
                        // 'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
                        'password'   => Hash::make('password'), // password
                    ],
                    [
                        'id'         => 4,
                        'name'       => 'YiEn',
                        'phone'      => '0198765454',
                        'email'      => '1211205578@student.mmu.edu.my',
                        'role_id'    => 2, //for admin role (staff)
                        // 'password'   => '$2y$10$3iWpLLrScRjF/HxYjGaQkeAjYdn.7.JJBarIaz7a1CzzkR1RC9g2e' // password
                        'password'   => Hash::make('password'), // password
                    ],

                ];

                // Insert admin data into the 'admin' table
                Admin::insert($admin);

                foreach (Admin::all() as $admin) {
                    File::copy(public_path('images/Seeder/Admin/' . $admin->id . '.jpg'), public_path('images/admin/' . $admin->id . '.jpg'));
                    $admin->admin_image = 'images/admin/' . $admin->id . '.jpg';
                    $admin->save();
                }
    }
}
