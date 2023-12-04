<?php

namespace Database\Seeders;

use App\Models\Product;
use App\Models\ProductStatus;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class ProductStatusTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        $statuses = [
            [
                'id'    => 1,
                'name' => 'active',
            ],
            [
                'id'    => 2,
                'name' => 'inactive',
            ],
        ];

        ProductStatus::insert($statuses);
    }
}
