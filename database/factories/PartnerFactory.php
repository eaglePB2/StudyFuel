<?php

namespace Database\Factories;

use Illuminate\Support\Str;
use Illuminate\Support\Facades\Hash;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\Partner>
 */
class PartnerFactory extends Factory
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
            'business_name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'business_email' => fake()->unique()->safeEmail(),
            'partner_name' => fake()->name(),
            'partner_image' => fake()->image(),
            'phone' => fake()->unique()->phoneNumber(),
            'tags' => fake()->text(),
            'address' => fake()->address(),
        ];
    }
}
