<?php

namespace Database\Seeders;

use App\Models\OrderStatus;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class OrderStatusTableSeeder extends Seeder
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
                    'name' => 'Ordered',
                ],
                [
                    'id'    => 2,
                    'name' => 'Pending to Process',
                ],
                [
                    'id'    => 3,
                    'name' => 'Processing Order',
                ],
                [
                    'id'    => 4,
                    'name' => 'Completed Order',
                ],
                [
                    'id'    => 5,
                    'name' => 'Pending to Receive Order',
                ],
                [
                    'id'    => 6,
                    'name' => 'Customer Received Order',
                ],
                [
                    'id'    => 7,
                    'name' => 'Order Cancelled',
                ],
                [
                    'id'    => 8,
                    'name' => 'Failed',
                ],
                [
                    'id'    => 9,
                    'name' => 'Refunded',
                ],
            ];

        OrderStatus::insert($statuses);
    }
}
