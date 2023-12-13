<?php

namespace Database\Seeders;

use App\Models\Product;
use Illuminate\Database\Seeder;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;

class ProductTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        // Product::factory(10)->create();

        $products =[
            [
                'id' => 1,
                'partner_id' => 1,
                'name' => 'Nasi Lemak Chicken',
                'tags' => 'Nasi Lemak,Chicken,Rice,Spicy,Hot,Malay Food',
                'description' => 'Nasi Lemak with Chicken',
                'price' => 7.00,
                'capsule_image' => 'alpha.png',
                'product_status_id' => 1,
            ],
            // Additional entries
            [
                'id' => 2,
                'partner_id' => rand(1, 10),
                'name' => 'Nasi Goreng',
                'tags' => 'Nasi Goreng,Fried Rice,Chicken,Egg,Spicy',
                'description' => 'Malaysian-style Fried Rice',
                'price' => 8.50,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 3,
                'partner_id' => rand(1, 10),
                'name' => 'Roti Canai with Curry',
                'tags' => 'Roti Canai,Curry,Breakfast,Indian Food',
                'description' => 'Indian flatbread with curry sauce',
                'price' => 6.50,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 4,
                'partner_id' => rand(1, 10),
                'name' => 'Satay Skewers',
                'tags' => 'Satay,Skewers,Chicken,Peanut Sauce,Grilled',
                'description' => 'Grilled chicken skewers with peanut sauce',
                'price' => 10.00,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 5,
                'partner_id' => rand(1, 10),
                'name' => 'Mee Goreng Mamak',
                'tags' => 'Mee Goreng,Fried Noodles,Mamak,Spicy',
                'description' => 'Spicy fried noodles with Indian influence',
                'price' => 9.00,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 6,
                'partner_id' => rand(1, 10),
                'name' => 'Char Kway Teow',
                'tags' => 'Char Kway Teow,Stir-Fried Noodles,Prawns,Chinese Food',
                'description' => 'Stir-fried flat rice noodles with prawns',
                'price' => 11.50,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 7,
                'partner_id' => rand(1, 10),
                'name' => 'Nasi Ayam Hainan',
                'tags' => 'Nasi Ayam Hainan,Hainanese Chicken Rice,Chicken,Soup',
                'description' => 'Hainanese-style chicken rice with soup',
                'price' => 12.00,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 8,
                'partner_id' => rand(1, 10),
                'name' => 'Laksa',
                'tags' => 'Laksa,Noodles,Spicy,Seafood,Soup',
                'description' => 'Spicy noodle soup with seafood',
                'price' => 10.50,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 9,
                'partner_id' => rand(1, 10),
                'name' => 'Nasi Kerabu',
                'tags' => 'Nasi Kerabu,Blue Rice,Fish,Crackers,Herbs',
                'description' => 'Herb-infused blue rice with fish and crackers',
                'price' => 13.00,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
            [
                'id' => 10,
                'partner_id' => rand(1, 10),
                'name' => 'Rendang',
                'tags' => 'Rendang,Beef,Coconut,Curry,Spicy',
                'description' => 'Slow-cooked beef in coconut and curry spices',
                'price' => 14.00,
                'capsule_image' => 'alpha',
                'product_status_id' => 1,
            ],
        ];

        Product::insert($products);


    }
}
