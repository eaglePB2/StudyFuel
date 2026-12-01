<?php

use App\Enums\OrderStatus;
use App\Models\FoodRating;
use App\Models\User;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->student = User::factory()->create();
    $this->headers = bearer($this->student);
});

it('shows the pickup token only while the order is active', function (OrderStatus $status, bool $shown) {
    $order = mkOrder($this->student, $status);

    $res = $this->getJson("/api/v1/orders/{$order->id}", $this->headers)->assertOk();

    expect($res->json('data.pickup_token'))->toBe($shown ? $order->pickup_token : null);
})->with([
    [OrderStatus::Paid, true], [OrderStatus::Preparing, true], [OrderStatus::Ready, true],
    [OrderStatus::Collected, false], [OrderStatus::PendingPayment, false], [OrderStatus::Expired, false],
    [OrderStatus::Cancelled, false], [OrderStatus::Failed, false],
]);

it('reports status_times and can_rate', function () {
    $order = mkOrder($this->student, OrderStatus::Ready, ['preparing_at' => now()->subMinutes(5), 'marked_ready_at' => now()]);

    $this->getJson("/api/v1/orders/{$order->id}", $this->headers)->assertOk()
        ->assertJsonPath('data.status_times.paid', '2026-11-30T10:00:00+08:00')
        ->assertJsonPath('data.status_times.preparing', '2026-11-30T09:55:00+08:00')
        ->assertJsonPath('data.status_times.ready', '2026-11-30T10:00:00+08:00')
        ->assertJsonPath('data.status_times.collected', null)
        ->assertJsonPath('data.can_rate', false);

    $done = mkOrder($this->student, OrderStatus::Collected);
    $this->getJson("/api/v1/orders/{$done->id}", $this->headers)
        ->assertJsonPath('data.can_rate', true)->assertJsonPath('data.status_times.collected', '2026-11-30T10:00:00+08:00');

    $unpaid = mkOrder($this->student, OrderStatus::PendingPayment);
    $this->getJson("/api/v1/orders/{$unpaid->id}", $this->headers)
        ->assertJsonPath('data.status_times', ['paid' => null, 'preparing' => null, 'ready' => null, 'collected' => null]);
});

it('includes item ids, food ids and the line rating', function () {
    $order = mkOrder($this->student, OrderStatus::Collected);
    $item = lineOf($order);
    $this->getJson("/api/v1/orders/{$order->id}", $this->headers)
        ->assertJsonPath('data.items.0.id', $item->id)->assertJsonPath('data.items.0.food_id', $item->food_id)
        ->assertJsonPath('data.items.0.rating', null);

    FoodRating::factory()->forItem($item)->create(['stars' => 4, 'comment' => 'Sambal was great']);
    $this->getJson("/api/v1/orders/{$order->id}", $this->headers)
        ->assertJsonPath('data.items.0.rating.stars', 4)
        ->assertJsonPath('data.items.0.rating.comment', 'Sambal was great')
        ->assertJsonPath('data.items.0.rating.updated_at', '2026-11-30T10:00:00+08:00');
});

it('hides another student\'s order as 404', function () {
    $order = mkOrder(User::factory()->create(), OrderStatus::Collected);

    $this->getJson("/api/v1/orders/{$order->id}", $this->headers)->assertNotFound()->assertJsonPath('code', 'not_found');
});
