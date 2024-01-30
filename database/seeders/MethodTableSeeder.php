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
            // [
            //     'name' => 'Ewallet',
            // ],
            [
                'name' => 'Paypal',
            ],
        //     [
        //         'name' => 'Cash',
        //     ],
        ];

        Method::insert($methods);
    }
}
