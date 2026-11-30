<?php

namespace Database\Factories;

use App\Models\Tag;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<Tag>
 */
class TagFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        $name = strtolower(fake()->unique()->word());

        return ['name' => $name, 'slug' => Str::slug($name)];
    }

    public function named(string $name): static
    {
        return $this->state(fn () => ['name' => strtolower($name), 'slug' => Str::slug($name)]);
    }
}
