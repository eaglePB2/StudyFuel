<?php

namespace Database\Factories;

use App\Models\Food;
use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<OrderItem>
 */
class OrderItemFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'order_id' => Order::factory(),
            'food_id' => Food::factory(),
            'name' => fake()->words(2, true),
            'unit_price_sen' => 500,
            'quantity' => 2,
            'line_total_sen' => 1000,
        ];
    }
}
