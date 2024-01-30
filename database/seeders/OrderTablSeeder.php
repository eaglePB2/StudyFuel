<?php

namespace Database\Seeders;

use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Database\Seeder;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;

class OrderTablSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        $order = [
            [
                'member_id' => 1,
                'quantity' => 3,
                'total_price' => 27.00,
                'method_id' => 1,
                'order_status_id' => 6,
                'payment_id' => 'PAYID-MVZQQII7DK00230EY628541A',
                'created_at' => '2023-12-01 12:00:00',
                'updated_at' => '2023-12-01 12:00:00',
            ],
            [
                'member_id' => 1,
                'quantity' => 1,
                'total_price' => 11.50,
                'method_id' => 1,
                'order_status_id' => 6,
                'payment_id' => 'PAYID-MVZQQII7DK00230EY628521A',
                'created_at' => '2024-01-24 13:00:00',
                'updated_at' => '2024-01-24 13:00:00',
            ],
        ];

        Order::insert($order);

        $orderItem = [
            [
                'order_id' => 1,
                'partner_id' => 4,
                'product_id' => 12,
                'product_name' => 'Snack Box',
                'product_quantity' => 1,
                'product_price' => 12.00,
                'order_status_id' => 6,
                'created_at' => '2023-12-01 12:00:00',
                'updated_at' => '2023-12-01 12:00:00',
            ],
            [
                'order_id' => 1,
                'partner_id' => 5,
                'product_id' => 13,
                'product_name' => 'Sirap Bandung',
                'product_quantity' => 1,
                'product_price' => 2.50,
                'order_status_id' => 6,
                'created_at' => '2023-12-01 12:00:00',
                'updated_at' => '2023-12-01 12:00:00',
            ],
            [
                'order_id' => 1,
                'partner_id' => 8,
                'product_id' => 22,
                'product_name' => 'Nasi Ayam Penyet',
                'product_quantity' => 1,
                'product_price' => 12.50,
                'order_status_id' => 6,
                'created_at' => '2023-12-01 12:00:00',
                'updated_at' => '2023-12-01 12:00:00',
            ],
            [
                'order_id' => 2,
                'partner_id' => 6,
                'product_id' => 16,
                'product_name' => 'Chicken Curry',
                'product_quantity' => 1,
                'product_price' => 11.50,
                'order_status_id' => 6,
                'created_at' => '2024-01-25 13:00:00',
                'updated_at' => '2024-01-25 13:00:00',
            ]
        ];

        OrderItem::insert($orderItem);

    }
}
