<?php

namespace Database\Factories;

use App\Models\Food;
use App\Models\Merchant;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Food>
 */
class FoodFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'merchant_id' => Merchant::factory(),
            'name' => fake()->unique()->words(3, true),
            'description' => fake()->sentence(),
            'price_sen' => fake()->numberBetween(300, 2500),
            'stock' => fake()->numberBetween(1, 50),
            'image_path' => null,
            'is_active' => true,
            'rating_average' => 0,
            'rating_count' => 0,
        ];
    }

    public function inactive(): static
    {
        return $this->state(fn () => ['is_active' => false]);
    }

    public function soldOut(): static
    {
        return $this->state(fn () => ['stock' => 0]);
    }

    public function rated(float $average, int $count): static
    {
        return $this->state(fn () => ['rating_average' => $average, 'rating_count' => $count]);
    }
}
