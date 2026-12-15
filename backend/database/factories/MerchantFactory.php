<?php

namespace Database\Factories;

use App\Enums\Role;
use App\Models\Merchant;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Merchant>
 */
class MerchantFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'user_id' => function () {
                $user = User::factory()->create();
                $user->forceFill(['role' => Role::Merchant])->save(); // `role` is not mass-assignable

                return $user->id;
            },
            'name' => fake()->unique()->company().' (demo)',
            'description' => fake()->sentence(),
            'address' => 'Block '.fake()->randomLetter().', ground floor',
            'phone' => '+6031234'.fake()->numerify('####'),
            'email' => fake()->unique()->safeEmail(),
            'image_path' => null,
            'is_active' => true,
            'slot_capacity' => 10,
        ];
    }

    public function inactive(): static
    {
        return $this->state(fn () => ['is_active' => false]);
    }
}
