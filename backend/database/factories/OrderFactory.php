<?php

namespace Database\Factories;

use App\Enums\OrderStatus;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Support\OrderCode;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Order>
 */
class OrderFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'code' => OrderCode::unique(),
            'user_id' => User::factory(),
            'merchant_id' => Merchant::factory(),
            'status' => OrderStatus::PendingPayment,
            'total_sen' => 1000,
            'expires_at' => now()->addMinutes(15),
            'paid_at' => null,
        ];
    }

    public function paid(): static
    {
        return $this->status(OrderStatus::Paid);
    }

    /** Paid-or-later statuses get a pickup token and every timestamp up to that step (the DB requires the token). */
    public function status(OrderStatus $status): static
    {
        return $this->state(function () use ($status) {
            $attributes = ['status' => $status];
            if ($status->isPaidOrLater()) {
                $attributes['pickup_token'] = Order::newPickupToken();
                foreach (OrderStatus::Paid->stepsTo($status) as $step) {
                    $attributes[$step->timestampColumn()] = now();
                }
                $attributes['paid_at'] = now();
            }

            if ($status === OrderStatus::Refunded) { // refunded after a normal paid order: token kept, paid, then refunded
                $attributes += ['pickup_token' => Order::newPickupToken(), 'paid_at' => now(), 'refunded_at' => now(), 'refund_reason' => 'Refunded in a test'];
            }

            return $attributes;
        });
    }
}
