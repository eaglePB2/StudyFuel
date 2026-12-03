<?php

use App\Models\Order;
use App\Models\User;

function pauseShop(object $shop, ?int $minutes = null): void
{
    $shop->forceFill(['paused_at' => now(), 'paused_until' => $minutes ? now()->addMinutes($minutes) : null])->save();
}

beforeEach(fn () => freezeAt('10:00:00'));

describe('browse', function () {
    it('shows a paused in-hours shop as is_paused and not open now', function () {
        $shop = mkOpenShop();
        pauseShop($shop, 30);

        $this->getJson('/api/v1/merchants', browseHeaders())->assertJsonPath('data.0.is_open_now', false)
            ->assertJsonPath('data.0.is_paused', true)
            ->assertJsonPath('data.0.paused_until', now()->addMinutes(30)->setTimezone('Asia/Kuala_Lumpur')->toIso8601String());
        $this->getJson("/api/v1/merchants/{$shop->id}", browseHeaders())->assertJsonPath('data.is_open_now', false)->assertJsonPath('data.is_paused', true);
        $this->getJson('/api/v1/foods/'.mkFood($shop)->id, browseHeaders())
            ->assertJsonPath('data.merchant.is_open_now', false)->assertJsonPath('data.merchant.is_paused', true);
    });

    it('answers paused_until null for a pause until reopened and is_paused false once expired', function () {
        pauseShop(mkOpenShop(['name' => 'A Until']));
        pauseShop(mkOpenShop(['name' => 'B Timed']), 15);
        $this->travel(16)->minutes();

        $rows = collect($this->getJson('/api/v1/merchants', browseHeaders())->json('data'))->keyBy('name');
        expect($rows['A Until'])->is_paused->toBeTrue()->paused_until->toBeNull()->is_open_now->toBeFalse()
            ->and($rows['B Timed'])->is_paused->toBeFalse()->paused_until->toBeNull()->is_open_now->toBeTrue();
    });

    it('lists paused shops after open ones', function () {
        pauseShop(mkOpenShop(['name' => 'A Paused']));
        mkOpenShop(['name' => 'B Open']);

        $this->getJson('/api/v1/merchants', browseHeaders())->assertJsonPath('data.*.name', ['B Open', 'A Paused']);
    });
});

describe('checkout', function () {
    it('blocks quote with merchant_paused and unblocks when the pause ends', function () {
        $shop = mkOpenShop();
        $food = mkFood($shop);
        pauseShop($shop, 15);

        $this->postJson(QUOTE, cartBody($shop, [[$food, 1]]), browseHeaders())
            ->assertOk()->assertJsonPath('data.blocking', 'merchant_paused')->assertJsonPath('data.can_order', false);

        $this->travel(16)->minutes();
        $this->postJson(QUOTE, cartBody($shop, [[$food, 1]]), browseHeaders())->assertJsonPath('data.blocking', null);
    });

    it('blocks create with cart_invalid and merchant_paused, creating nothing', function () {
        $shop = mkOpenShop();
        $food = mkFood($shop);
        pauseShop($shop);

        $this->postJson('/api/v1/orders', cartBody($shop, [[$food, 1]]), bearer(User::factory()->create()))
            ->assertUnprocessable()->assertJsonPath('code', 'cart_invalid')->assertJsonPath('quote.blocking', 'merchant_paused');
        expect(Order::count())->toBe(0);
    });

    it('keeps the precedence unavailable > closed > paused > closing_soon', function () {
        $closed = mkShop(); // no hours
        pauseShop($closed);
        $this->postJson(QUOTE, cartBody($closed, [[mkFood($closed), 1]]), browseHeaders())->assertJsonPath('data.blocking', 'merchant_closed');

        $inactive = mkOpenShop(['is_active' => false]);
        pauseShop($inactive);
        $this->postJson(QUOTE, cartBody($inactive, [[mkFood($inactive), 1]]), browseHeaders())->assertJsonPath('data.blocking', 'merchant_unavailable');

        freezeAt('21:45:00'); // closes 22:00
        $soon = mkOpenShop();
        $food = mkFood($soon);
        $this->postJson(QUOTE, cartBody($soon, [[$food, 1]]), browseHeaders())->assertJsonPath('data.blocking', 'closing_soon');
        pauseShop($soon);
        $this->postJson(QUOTE, cartBody($soon, [[$food, 1]]), browseHeaders())->assertJsonPath('data.blocking', 'merchant_paused');
    });

    it('still captures a payment started before the pause', function () {
        [$id, , $headers] = pendingOrder($this);
        approveFakePayment($id);
        pauseShop(Order::findOrFail($id)->merchant);

        $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');
    });
});
