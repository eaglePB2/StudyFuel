<?php

use App\Enums\OrderStatus;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
});

function handover(array $body, array $headers)
{
    return test()->postJson('/api/v1/partner/handover', $body, $headers);
}

it('hands over by pickup token', function (OrderStatus $from) {
    $order = mkPartnerOrder($this->shop, $from);

    $response = handover(['pickup_token' => $order->pickup_token], $this->headers)->assertOk()
        ->assertJsonPath('data.id', $order->id)->assertJsonPath('data.status', 'collected');

    expect($order->fresh()->status)->toBe(OrderStatus::Collected)
        ->and($response->getContent())->not->toContain($order->pickup_token)->not->toContain('pickup_token');
})->with(OrderStatus::active());

it('hands over by code however it is typed', function (callable $type) {
    $order = mkPartnerOrder($this->shop);

    handover(['code' => $type($order->code)], $this->headers)->assertOk()->assertJsonPath('data.code', $order->code);

    expect($order->fresh()->status)->toBe(OrderStatus::Collected);
})->with([
    'exact' => [fn (string $c) => $c],
    'lowercase' => [fn (string $c) => strtolower($c)],
    'no prefix' => [fn (string $c) => substr($c, 3)],
    'no prefix lowercase' => [fn (string $c) => strtolower(substr($c, 3))],
    'padded' => [fn (string $c) => "  {$c}\t "],
]);

it('stamps skipped steps with the same time', function (OrderStatus $from) {
    $order = mkPartnerOrder($this->shop, $from);
    $this->travel(5)->minutes();

    handover(['code' => $order->code], $this->headers)->assertOk();

    $order->refresh();
    expect($order->collected_at->toDateTimeString())->toBe(now()->toDateTimeString());
    if ($from === OrderStatus::Paid) {
        expect($order->preparing_at->equalTo($order->marked_ready_at))->toBeTrue()
            ->and($order->marked_ready_at->equalTo($order->collected_at))->toBeTrue();
    }
    if ($from === OrderStatus::Preparing) {
        expect($order->marked_ready_at->equalTo($order->collected_at))->toBeTrue();
    }
})->with(OrderStatus::active());

it('answers already_collected with the order and leaves collected_at alone', function (string $by) {
    $order = mkPartnerOrder($this->shop, OrderStatus::Collected, ['collected_at' => now()->subHour()]);
    $before = $order->fresh()->collected_at;

    $response = handover([$by => $by === 'code' ? $order->code : $order->pickup_token], $this->headers)->assertStatus(422)
        ->assertJsonPath('code', 'already_collected')->assertJsonPath('order.status', 'collected')->assertJsonPath('order.id', $order->id);

    expect($response->json())->toHaveKeys(['message', 'code', 'order'])->toHaveCount(3)
        ->and($response->json('order'))->toBe($this->getJson("/api/v1/partner/orders/{$order->id}", $this->headers)->json('data'))
        ->and($response->getContent())->not->toContain($order->pickup_token)->not->toContain('pickup_token')
        ->and($order->fresh()->collected_at->equalTo($before))->toBeTrue();
})->with(['code', 'pickup_token']);

it('refuses the second of two handovers', function () {
    $order = mkPartnerOrder($this->shop);

    handover(['code' => $order->code], $this->headers)->assertOk();
    $this->travel(1)->minutes();
    handover(['code' => $order->code], $this->headers)->assertStatus(422)->assertJsonPath('code', 'already_collected');
});

it('gives the same 404 for unknown, other-shop and never-paid orders', function () {
    $other = mkPartnerOrder(mkShop());
    $unknown = handover(['code' => 'SF-ABCD22'], $this->headers)->assertNotFound()->assertJsonPath('code', 'not_found')->getContent();

    $attempts = [
        ['code' => $other->code], ['pickup_token' => $other->pickup_token],
        ['pickup_token' => str_repeat('a', 43)],
    ];
    foreach ([OrderStatus::PendingPayment, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Failed] as $status) {
        $attempts[] = ['code' => mkPartnerOrder($this->shop, $status)->code];
    }

    foreach ($attempts as $body) {
        expect(handover($body, $this->headers)->assertNotFound()->getContent())->toBe($unknown);
    }
    expect($other->fresh()->status)->toBe(OrderStatus::Paid);
});

it('rejects bad bodies with field validation errors', function (array $body) {
    $order = mkPartnerOrder($this->shop);
    $body = array_map(fn ($v) => is_string($v) ? (['@code' => $order->code, '@token' => $order->pickup_token][$v] ?? $v) : $v, $body);

    handover($body, $this->headers)->assertUnprocessable()->assertJsonStructure(['message', 'errors'])->assertJsonMissingPath('code');

    expect($order->fresh()->status)->toBe(OrderStatus::Paid);
})->with([
    'neither' => [[]],
    'both' => [['code' => '@code', 'pickup_token' => '@token']],
    'null code' => [['code' => null]],
    'empty code' => [['code' => '']],
    'array code' => [['code' => ['SF-ABCD22']]],
    'number code' => [['code' => 123456]],
    'array token' => [['pickup_token' => ['x']]],
    'short code' => [['code' => 'ABC']],
    'ambiguous letters' => [['code' => 'SF-0O1IL2']],
    'short token' => [['pickup_token' => 'abc']],
    'long token' => [['pickup_token' => 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa']],
    'padding in token' => [['pickup_token' => 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa=']],
]);
