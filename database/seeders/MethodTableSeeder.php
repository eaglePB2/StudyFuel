<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\Method;

class MethodTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        $methods = [
            [
                'name' => 'Cash',
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'Online Banking',
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'Paypal',
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ];

        Method::insert($methods);
    }
}
