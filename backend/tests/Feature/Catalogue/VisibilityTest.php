<?php

use App\Models\Food;
use App\Models\Order;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->shop = mkOpenShop();
    $this->seen = mkFood($this->shop, ['name' => 'Seen Rice'], ['rice']);
    $this->hidden = mkFood($this->shop, ['name' => 'Hidden Rice'], ['rice', 'secret']);
    $this->hidden->forceFill(['admin_hidden_at' => now(), 'admin_hidden_reason' => 'Because'])->save();
    $this->headers = browseHeaders();
});

it('scopes visibleToStudents to on the menu, not removed, in a listed shop', function () {
    $off = mkFood($this->shop, ['is_active' => false]);
    $gone = tap(mkFood($this->shop), fn (Food $f) => $f->delete());
    $unlisted = mkFood(mkShop(['is_active' => false]));

    $ids = Food::visibleToStudents()->pluck('id')->all();

    expect($ids)->toBe([$this->seen->id])
        ->and(Food::onMenu()->pluck('id')->sort()->values()->all())->toBe(collect([$this->seen->id, $unlisted->id])->sort()->values()->all())
        ->and([$off->id, $gone->id])->each->not->toBeIn($ids);
});

it('hides an admin-hidden food from the list, detail, search, tag filter and merchant filter', function () {
    $names = fn (string $query) => $this->getJson("/api/v1/foods?{$query}", $this->headers)->assertOk()->json('data.*.name');

    expect($names(''))->toBe(['Seen Rice'])
        ->and($names('q=hidden'))->toBe([])
        ->and($names('q=rice'))->toBe(['Seen Rice'])
        ->and($names('tags[]=secret'))->toBe([])
        ->and($names('tags[]=rice'))->toBe(['Seen Rice'])
        ->and($names("merchant_id={$this->shop->id}"))->toBe(['Seen Rice']);
    $this->getJson("/api/v1/foods/{$this->hidden->id}", $this->headers)->assertNotFound();
    $this->getJson("/api/v1/foods/{$this->seen->id}", $this->headers)->assertOk();
});

it('hides the reviews of an admin-hidden food', function () {
    $this->getJson("/api/v1/foods/{$this->hidden->id}/reviews", $this->headers)->assertNotFound();
    $this->getJson("/api/v1/foods/{$this->seen->id}/reviews", $this->headers)->assertOk();
});

it('leaves an admin-hidden food out of popular tags and the shop tags', function () {
    $popular = collect($this->getJson('/api/v1/tags/popular', $this->headers)->assertOk()->json('data'))->keyBy('slug');

    expect($popular->keys()->all())->toBe(['rice'])->and($popular['rice']['food_count'])->toBe(1);
    $this->getJson("/api/v1/merchants/{$this->shop->id}", $this->headers)->assertJsonPath('data.tags', ['rice']);
});

it('keeps a food hidden when the partner switches it on', function () {
    $this->hidden->update(['is_active' => true]);

    expect($this->getJson('/api/v1/foods?q=hidden', $this->headers)->json('data'))->toBe([]);
});

it('gives the same cart_invalid error to a hidden food at checkout, in the quote and on order create', function () {
    $this->hidden->update(['stock' => 5]);
    $body = cartBody($this->shop, [[$this->hidden, 1]]);

    $quote = $this->postJson('/api/v1/checkout/quote', $body, $this->headers)->assertOk();
    expect($quote->json('data.lines.0.problem'))->toBe('unavailable')->and($quote->json('data.can_order'))->toBeFalse();

    $this->postJson('/api/v1/orders', $body, $this->headers)->assertUnprocessable()->assertJsonPath('code', 'cart_invalid');
    expect(Order::count())->toBe(0);
});

it('lets a restored food be ordered again', function () {
    $this->hidden->forceFill(['admin_hidden_at' => null, 'admin_hidden_reason' => null, 'stock' => 5])->save();

    $this->postJson('/api/v1/checkout/quote', cartBody($this->shop, [[$this->hidden, 1]]), $this->headers)
        ->assertOk()->assertJsonPath('data.can_order', true);
});
