<?php

namespace Database\Seeders;

use App\Models\Product;
use App\Models\Partner;
use Illuminate\Database\Seeder;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Support\Facades\File;

class ProductTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        // Product::factory(10)->create();

        $partners = Partner::all();
        // Create a mapping array to link partner email to partner_id
        $emailToPartnerIdMap = [];
        foreach ($partners as $partner) {
            $emailToPartnerIdMap[$partner->email] = $partner->id;
        }

        $partnerId1 = $emailToPartnerIdMap['wongsauyong@gmail.com'];
        $partnerId2 = $emailToPartnerIdMap['rhodaharber@gmail.com'];
        $partnerId3 = $emailToPartnerIdMap['mohamadazwan@gmail.com'];
        $partnerId4 = $emailToPartnerIdMap['emilyyap@gmail.com'];
        $partnerId5 = $emailToPartnerIdMap['mohamadisa@gmail.com'];
        $partnerId6 = $emailToPartnerIdMap['ravindersingh@gmail.com'];
        $partnerId7 = $emailToPartnerIdMap['eliza@gmail.com'];
        $partnerId8 = $emailToPartnerIdMap['aiman@gmail.com'];
        $partnerId9 = $emailToPartnerIdMap['najjah@gmail.com'];

        $products = [
            [
                'id' => 1,
                'partner_id' => $partnerId1,
                'name' => 'Vegetarian Mixed Rice',
                'tags' => 'Mixed Rice, Vegetarian, Healthy',
                'description' => 'A delicious and nutritious mix of vegetarian ingredients and rice.',
                'quantity' => rand(50, 100),
                'price' => 10.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 2,
                'partner_id' => $partnerId1,
                'name' => 'Halal Chinese Dumplings',
                'tags' => 'Halal Food, Chinese Food, Dumplings',
                'description' => 'Authentic Chinese dumplings with halal-certified ingredients.',
                'quantity' => rand(50, 100),
                'price' => 8.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 3,
                'partner_id' => $partnerId1,
                'name' => 'Chilled Beverages Combo',
                'tags' => 'Beverages, Refreshing Drinks',
                'description' => 'A combo of various chilled beverages to beat the heat.',
                'quantity' => rand(50, 100),
                'price' => 3.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 4,
                'partner_id' => $partnerId2,
                'name' => 'Halal Cupcakes Assortment',
                'tags' => 'Halal, Cupcakes, Assorted Flavors',
                'description' => 'A delightful assortment of halal-certified cupcakes with various flavors.',
                'quantity' => rand(50, 100),
                'price' => 12.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 5,
                'partner_id' => $partnerId2,
                'name' => 'Freshly Baked Bread Loaves',
                'tags' => 'Halal, Bread, Freshly Baked',
                'description' => 'Soft and freshly baked halal-certified bread loaves for your enjoyment.',
                'quantity' => rand(50, 100),
                'price' => 6.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 6,
                'partner_id' => $partnerId2,
                'name' => 'Refreshing Beverage Combo',
                'tags' => 'Halal, Beverages, Refreshing Drinks',
                'description' => 'A combo of halal-certified refreshing beverages to quench your thirst.',
                'quantity' => rand(50, 100),
                'price' => 7.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 7,
                'partner_id' => $partnerId3,
                'name' => 'Halal Malay Nasi Lemak',
                'tags' => 'Halal Food, Malay Food, Nasi Lemak',
                'description' => 'Authentic halal Malay Nasi Lemak with all the delicious condiments.',
                'quantity' => rand(50, 100),
                'price' => 9.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 8,
                'partner_id' => $partnerId3,
                'name' => 'Spicy Rendang Rice Set',
                'tags' => 'Halal Food, Malay Food, Rendang, Spicy',
                'description' => 'A flavorful and spicy rendang rice set for those who love a kick in their meal.',
                'quantity' => rand(50, 100),
                'price' => 11.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 9,
                'partner_id' => $partnerId3,
                'name' => 'Halal Beverage Delight',
                'tags' => 'Halal, Beverages, Refreshing Drinks',
                'description' => 'A delightful assortment of halal-certified refreshing beverages.',
                'quantity' => rand(50, 100),
                'price' => 8.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 10,
                'partner_id' => $partnerId4,
                'name' => 'Matcha Latte',
                'tags' => 'Matcha,Latte,Beverage,Green Tea',
                'description' => 'Smooth and creamy matcha latte, perfect for green tea enthusiasts.',
                'quantity' => rand(50, 100),
                'price' => 8.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 11,
                'partner_id' => $partnerId4,
                'name' => 'Cinnamon Roll',
                'tags' => 'Cinnamon,Roll,Bakery,Sweet',
                'description' => 'Freshly baked cinnamon roll with a gooey cinnamon filling and sweet glaze.',
                'quantity' => rand(50, 100),
                'price' => 4.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 12,
                'partner_id' => $partnerId4,
                'name' => 'Snack Box',
                'tags' => 'Snack,Box,Assorted,Snacks',
                'description' => 'A delightful assortment of snacks, perfect for a quick bite or sharing.',
                'quantity' => rand(50, 100),
                'price' => 12.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 13,
                'partner_id' => $partnerId5,
                'name' => 'Sirap Bandung',
                'tags' => 'Sirap Bandung,Rose Syrup,Beverage,Milk',
                'description' => 'A refreshing Malaysian drink made with rose syrup, milk, and ice.',
                'quantity' => rand(50, 100),
                'price' => 2.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 14,
                'partner_id' => $partnerId5,
                'name' => 'Kopi O',
                'tags' => 'Kopi O,Malaysian Coffee,Beverage,Black Coffee',
                'description' => 'Strong and bold Malaysian black coffee, perfect for coffee enthusiasts.',
                'quantity' => rand(50, 100),
                'price' => 2.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 15,
                'partner_id' => $partnerId5,
                'name' => 'Teh Tarik',
                'tags' => 'Teh Tarik,Malaysian Tea,Beverage,Condensed Milk',
                'description' => 'A popular Malaysian pulled tea with sweet condensed milk, perfectly brewed for a comforting drink.',
                'quantity' => rand(50, 100),
                'price' => 2.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 16,
                'partner_id' => $partnerId6,
                'name' => 'Chicken Curry',
                'tags' => 'Chicken Curry,Indian Food,Spicy,Curry',
                'description' => 'A flavorful and aromatic chicken curry with a blend of Indian spices.',
                'quantity' => rand(50, 100),
                'price' => 11.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 17,
                'partner_id' => $partnerId6,
                'name' => 'Samosas',
                'tags' => 'Samosas,Indian Snack,Spiced Potatoes,Pastry',
                'description' => 'Crispy pastry filled with spiced potatoes, a popular Indian snack.',
                'quantity' => rand(50, 100),
                'price' => 7.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 18,
                'partner_id' => $partnerId6,
                'name' => 'Masala Chai',
                'tags' => 'Masala Chai,Indian Tea,Beverage,Spices',
                'description' => 'Traditional Indian spiced tea, brewed to perfection for a rich and aromatic experience.',
                'quantity' => rand(50, 100),
                'price' => 4.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 19,
                'partner_id' => $partnerId7,
                'name' => 'Nasi Goreng',
                'tags' => 'Nasi Goreng,Indonesian Food,Fried Rice,Spicy',
                'description' => 'Delicious Indonesian-style fried rice with a spicy kick.',
                'quantity' => rand(50, 100),
                'price' => 9.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 20,
                'partner_id' => $partnerId7,
                'name' => 'Nasi Goreng Pattaya',
                'tags' => 'Nasi Goreng Pattaya,Indonesian Food,Fried Rice,Egg Wrap',
                'description' => 'Fried rice wrapped in a thin omelette, creating a delightful Nasi Goreng Pattaya experience.',
                'quantity' => rand(50, 100),
                'price' => 11.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 21,
                'partner_id' => $partnerId7,
                'name' => 'Nasi Goreng Kampung',
                'tags' => 'Nasi Goreng Kampung,Indonesian Food,Fried Rice,Traditional',
                'description' => 'Homestyle Indonesian fried rice with a mix of vegetables and traditional spices.',
                'quantity' => rand(50, 100),
                'price' => 10.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 22,
                'partner_id' => $partnerId8,
                'name' => 'Nasi Ayam Penyet',
                'tags' => 'Nasi Ayam Penyet,Malay Food,Smashed Chicken Rice,Spicy',
                'description' => 'Fragrant rice served with smashed fried chicken, accompanied by spicy sambal.',
                'quantity' => rand(50, 100),
                'price' => 12.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 23,
                'partner_id' => $partnerId8,
                'name' => 'Mee Goreng',
                'tags' => 'Mee Goreng,Malay Food,Fried Noodles,Spicy',
                'description' => 'Stir-fried noodles with a mix of vegetables, tofu, and a flavorful spicy sauce.',
                'quantity' => rand(50, 100),
                'price' => 9.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 24,
                'partner_id' => $partnerId8,
                'name' => 'Teh Tarik',
                'tags' => 'Teh Tarik,Malaysian Tea,Beverage,Condensed Milk',
                'description' => 'A popular Malaysian pulled tea with sweet condensed milk, perfectly brewed for a comforting drink.',
                'quantity' => rand(50, 100),
                'price' => 2.50,
                'product_status_id' => 1,
            ],
            [
                'id' => 25,
                'partner_id' => $partnerId9,
                'name' => 'Laksa',
                'tags' => 'Laksa,Malay Food,Spicy Noodle Soup,Seafood',
                'description' => 'A flavorful and spicy noodle soup with a rich seafood broth, a specialty of Johor.',
                'quantity' => rand(50, 100),
                'price' => 13.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 26,
                'partner_id' => $partnerId9,
                'name' => 'Nasi Kerabu',
                'tags' => 'Nasi Kerabu,Malay Food,Blue Rice,Herbs',
                'description' => 'Blue-colored rice served with an assortment of herbs, vegetables, and flavorful condiments.',
                'quantity' => rand(50, 100),
                'price' => 11.00,
                'product_status_id' => 1,
            ],
            [
                'id' => 27,
                'partner_id' => $partnerId9,
                'name' => 'Ice Kacang ABC',
                'tags' => 'Ice Kacang,Malaysian Dessert,Shaved Ice,Condiments',
                'description' => 'A delightful Malaysian dessert featuring shaved ice, colorful condiments, and sweet syrups.',
                'quantity' => rand(50, 100),
                'price' => 6.00,
                'product_status_id' => 1,
            ],
        ];

        Product::insert($products);

        foreach (Product::all() as $product) {
            if ($product->photo) {
                $product->clearMediaCollection('photo');
            }
            File::copy(public_path('images/Seeder/Product/' . $product->id . '.png'), public_path('images/temp/' . $product->id . '.png'));
            $product->addMedia(public_path('images/temp/' . $product->id . '.png'))->toMediaCollection('productImage');

            $product->capsule_image = $product->productImage->ori_img;
            $product->update();
        }
    }
}
