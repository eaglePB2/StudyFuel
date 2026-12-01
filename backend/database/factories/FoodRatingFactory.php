<?php

namespace Database\Factories;

use App\Models\FoodRating;
use App\Models\OrderItem;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * Use `forItem()` to tie the rating to an order line (user and food come from it).
 *
 * @extends Factory<FoodRating>
 */
class FoodRatingFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return ['stars' => 4, 'comment' => null, 'hidden_at' => null];
    }

    public function forItem(OrderItem $item): static
    {
        return $this->state(fn () => [
            'order_item_id' => $item->id,
            'user_id' => $item->order->user_id,
            'food_id' => $item->food_id,
        ]);
    }

    public function hidden(): static
    {
        return $this->state(fn () => ['hidden_at' => now()]);
    }
}
