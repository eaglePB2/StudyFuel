<?php

namespace Database\Seeders;

use App\Models\Role;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;

class RolesTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        DB::statement("SET FOREIGN_KEY_CHECKS=0");
        DB::table("roles")->truncate();
        $roles = [
            [
                'id'    => 1,
                'role_type' => 'admin',
                'role_name' => 'administrator',
            ],
            [
                'id'    => 2,
                'role_type' => 'admin',
                'role_name' => 'staff',
            ],
            // [
            //     'id'    => 3,
            //     'role_type' => 'customers',
            //     'role_name' => 'client',
            // ],
            // [
            //     'id'    => 4,
            //     'role_type' => 'merchant',
            //     'role_name' => 'merchant',
            // ],
            // [
            //     'id'    => 5,
            //     'role_type' => 'merchant',
            //     'role_name' => 'staff',
            // ],
            // [
            //     'id'    => 6,
            //     'role_type' => 'rider',
            //     'role_name' => 'rider',
            // ],

        ];

        Role::insert($roles);
    }
}
