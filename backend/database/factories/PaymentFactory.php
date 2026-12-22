<?php

namespace Database\Factories;

use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Models\Payment;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<Payment>
 */
class PaymentFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'order_id' => Order::factory(),
            'driver' => 'fake',
            'provider_order_id' => 'DEMO-'.Str::upper(Str::random(12)),
            'status' => PaymentStatus::Created,
            'amount_sen' => 1000,
            'captured_at' => null,
            'payload' => null,
        ];
    }
}
