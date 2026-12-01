<?php

use App\Enums\OrderStatus;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\User;

beforeEach(fn () => freezeAt('10:00:00'));

it('cancels a pending order', function () {
    $student = User::factory()->create();
    $order = Order::factory()->create(['user_id' => $student->id]);

    $this->postJson("/api/v1/orders/{$order->id}/cancel", [], bearer($student))
        ->assertOk()->assertJsonPath('data.status', 'cancelled');

    expect($order->fresh()->status)->toBe(OrderStatus::Cancelled);
});

it('answers 200 for an already cancelled order', function () {
    $student = User::factory()->create();
    $order = Order::factory()->status(OrderStatus::Cancelled)->create(['user_id' => $student->id]);

    $this->postJson("/api/v1/orders/{$order->id}/cancel", [], bearer($student))
        ->assertOk()->assertJsonPath('data.status', 'cancelled');
});

it('answers 422 order_not_payable when cancelling any other status', function (OrderStatus $status) {
    $student = User::factory()->create();
    $order = Order::factory()->status($status)->create(['user_id' => $student->id]);

    $this->postJson("/api/v1/orders/{$order->id}/cancel", [], bearer($student))
        ->assertUnprocessable()->assertJsonPath('code', 'order_not_payable');

    expect($order->fresh()->status)->toBe($status);
})->with([OrderStatus::Paid, OrderStatus::Failed, OrderStatus::Expired]);

it('treats an overdue pending order as expired when cancelling', function () {
    $student = User::factory()->create();
    $order = Order::factory()->create(['user_id' => $student->id, 'expires_at' => now()->subSecond()]);

    $this->postJson("/api/v1/orders/{$order->id}/cancel", [], bearer($student))
        ->assertUnprocessable()->assertJsonPath('code', 'order_not_payable');

    expect($order->fresh()->status)->toBe(OrderStatus::Expired);
});

it('shows the student\'s own order', function () {
    $student = User::factory()->create();
    $order = Order::factory()->paid()->create(['user_id' => $student->id, 'total_sen' => 1000, 'paid_at' => now()]);
    OrderItem::factory()->create(['order_id' => $order->id, 'name' => 'Nasi Lemak', 'unit_price_sen' => 500, 'quantity' => 2, 'line_total_sen' => 1000]);

    $this->getJson("/api/v1/orders/{$order->id}", bearer($student))
        ->assertOk()
        ->assertJsonPath('data.id', $order->id)
        ->assertJsonPath('data.code', $order->code)
        ->assertJsonPath('data.status', 'paid')
        ->assertJsonPath('data.merchant.id', $order->merchant_id)
        ->assertJsonPath('data.items.0.name', 'Nasi Lemak')
        ->assertJsonPath('data.paid_at', '2026-11-30T10:00:00+08:00')
        ->assertJsonPath('data.ready_at', '2026-11-30T10:30:00+08:00');
});

it('shows an overdue pending order as expired and saves that', function () {
    $student = User::factory()->create();
    $order = Order::factory()->create(['user_id' => $student->id, 'expires_at' => now()->subMinute()]);

    $this->getJson("/api/v1/orders/{$order->id}", bearer($student))->assertOk()->assertJsonPath('data.status', 'expired');

    expect($order->fresh()->status)->toBe(OrderStatus::Expired);
});

it('expires only unpaid orders past their time', function () {
    $paid = Order::factory()->paid()->create(['expires_at' => now()->subHour()]);
    $fresh = Order::factory()->create(['expires_at' => now()->addMinute()]);

    $paid->expireIfDue();
    $fresh->expireIfDue();

    expect($paid->fresh()->status)->toBe(OrderStatus::Paid)->and($fresh->fresh()->status)->toBe(OrderStatus::PendingPayment);
});

it('expires exactly at expires_at', function () {
    $order = Order::factory()->create(['expires_at' => now()]);

    expect($order->expireIfDue()->status)->toBe(OrderStatus::PendingPayment); // not past yet

    freezeAt('10:00:01');
    expect($order->expireIfDue()->status)->toBe(OrderStatus::Expired);
});
