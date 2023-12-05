<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\Product>
 */
class ProductFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            //
            'partner_id' => fake()->numberBetween(1, 10),
            'name' => fake()->name(),
            'tags' => fake()->text(),
            'description' => fake()->text(),
            'quantity' => fake()->numberBetween(1, 100),
            'price' => fake()->randomFloat(2, 1, 100),
            'capsule_image' => fake()->image(),
            'status_id' => 1,
        ];
    }
}
