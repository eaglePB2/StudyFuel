<?php

use App\Enums\OrderStatus;
use App\Models\Order;
use App\Models\Payment;

it('expires only unpaid, uncharged orders past their expiry', function () {
    $past = now()->subMinute();
    $due = Order::factory()->status(OrderStatus::PendingPayment)->create(['expires_at' => $past]);
    $future = Order::factory()->status(OrderStatus::PendingPayment)->create(['expires_at' => now()->addMinutes(5)]);
    $charged = Order::factory()->status(OrderStatus::PendingPayment)->create(['expires_at' => $past]);
    Payment::factory()->create(['order_id' => $charged->id, 'capture_id' => 'CAP-1']);
    $paid = Order::factory()->status(OrderStatus::Paid)->create(['expires_at' => $past]);

    $this->artisan('orders:expire')->expectsOutput('Expired 1 order(s).')->assertSuccessful();

    expect($due->fresh()->status)->toBe(OrderStatus::Expired)
        ->and($future->fresh()->status)->toBe(OrderStatus::PendingPayment)
        ->and($charged->fresh()->status)->toBe(OrderStatus::PendingPayment)
        ->and($paid->fresh()->status)->toBe(OrderStatus::Paid);
});
