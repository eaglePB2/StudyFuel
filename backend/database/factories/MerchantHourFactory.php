<?php

namespace Database\Factories;

use App\Models\Merchant;
use App\Models\MerchantHour;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<MerchantHour>
 */
class MerchantHourFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'merchant_id' => Merchant::factory(),
            'weekday' => 1,
            'opens_at' => '08:00',
            'closes_at' => '17:00',
            'break_starts_at' => null,
            'break_ends_at' => null,
        ];
    }

    public function onWeekday(int $weekday): static
    {
        return $this->state(fn () => ['weekday' => $weekday]);
    }

    public function withBreak(string $starts = '12:00', string $ends = '14:00'): static
    {
        return $this->state(fn () => ['break_starts_at' => $starts, 'break_ends_at' => $ends]);
    }
}
