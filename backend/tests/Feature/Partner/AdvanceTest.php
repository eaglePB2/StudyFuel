<?php

use App\Enums\OrderStatus;
use App\Models\Order;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
});

function partnerAdvance(Order|int $order, mixed $status, array $headers)
{
    return test()->postJson('/api/v1/partner/orders/'.($order instanceof Order ? $order->id : $order).'/advance', ['status' => $status], $headers);
}

it('moves an order forward and returns the PartnerOrder without the token', function (OrderStatus $from, string $to) {
    $order = mkPartnerOrder($this->shop, $from);

    $response = partnerAdvance($order, $to, $this->headers)->assertOk()->assertJsonPath('data.id', $order->id)->assertJsonPath('data.status', $to);

    expect($response->getContent())->not->toContain($order->pickup_token)->not->toContain('pickup_token')
        ->and($order->fresh()->status->value)->toBe($to);
})->with([[OrderStatus::Paid, 'preparing'], [OrderStatus::Paid, 'ready'], [OrderStatus::Preparing, 'ready']]);

it('stamps a skipped step with the same time', function () {
    $order = mkPartnerOrder($this->shop);
    $this->travel(5)->minutes();

    partnerAdvance($order, 'ready', $this->headers)->assertOk();

    $order->refresh();
    expect($order->preparing_at->equalTo($order->marked_ready_at))->toBeTrue()
        ->and($order->marked_ready_at->toDateTimeString())->toBe(now()->toDateTimeString());
});

it('refuses same-step, backwards and collected moves with invalid_transition', function (OrderStatus $from, mixed $to) {
    $order = mkPartnerOrder($this->shop, $from);

    partnerAdvance($order, $to, $this->headers)->assertStatus(422)->assertJsonPath('code', 'invalid_transition')->assertJsonMissingPath('errors');

    expect($order->fresh()->status)->toBe($from);
})->with([
    [OrderStatus::Preparing, 'preparing'], [OrderStatus::Ready, 'ready'], [OrderStatus::Ready, 'preparing'],
    [OrderStatus::Paid, 'collected'], [OrderStatus::Ready, 'collected'], [OrderStatus::Paid, 'paid'],
    [OrderStatus::Paid, 'bogus'], [OrderStatus::Paid, ''], [OrderStatus::Paid, null], [OrderStatus::Paid, 'failed'],
    [OrderStatus::Paid, [['ready']]], [OrderStatus::Paid, 5],
    [OrderStatus::Collected, 'ready'], [OrderStatus::Collected, 'preparing'],
]);

it('404s other shops, unknown ids and never-paid orders, before any 422', function () {
    $other = mkPartnerOrder(mkShop());
    partnerAdvance($other, 'ready', $this->headers)->assertNotFound()->assertJsonPath('code', 'not_found');
    partnerAdvance(999999, 'ready', $this->headers)->assertNotFound();
    partnerAdvance($other, 'garbage', $this->headers)->assertNotFound(); // not 422

    foreach ([OrderStatus::PendingPayment, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Failed] as $status) {
        $order = mkPartnerOrder($this->shop, $status);
        partnerAdvance($order, 'ready', $this->headers)->assertNotFound();
        expect($order->fresh()->status)->toBe($status);
    }
    expect($other->fresh()->status)->toBe(OrderStatus::Paid);
});

it('lets a deactivated shop finish its already-paid orders (deactivation only stops new orders)', function () {
    $this->shop->update(['is_active' => false]);
    $order = mkPartnerOrder($this->shop);

    $this->getJson('/api/v1/partner/orders?scope=active', $this->headers)->assertOk()->assertJsonPath('data.0.id', $order->id);
    $this->getJson("/api/v1/partner/orders/{$order->id}", $this->headers)->assertOk();
    partnerAdvance($order, 'preparing', $this->headers)->assertOk();
    $this->postJson('/api/v1/partner/handover', ['code' => $order->code], $this->headers)->assertOk()->assertJsonPath('data.status', 'collected');
});
