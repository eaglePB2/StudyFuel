<?php

use App\Services\Admin\Moderation;

beforeEach(function () {
    salesNow();
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
    $this->food = mkFood($this->shop, ['name' => 'Nasi Lemak']);
});

it('shows admin_hidden on a food, null when not hidden', function () {
    $other = mkFood($this->shop, ['name' => 'Teh']);
    $this->food->forceFill(['admin_hidden_at' => '2026-12-03 05:00:00', 'admin_hidden_reason' => 'Misleading photo'])->save();

    $rows = collect($this->getJson(MENU, $this->headers)->assertOk()->json('data'))->keyBy('name');

    expect($rows['Nasi Lemak']['admin_hidden'])->toBe(['at' => '2026-12-03T13:00:00+08:00', 'reason' => 'Misleading photo'])
        ->and($rows['Teh']['admin_hidden'])->toBeNull()
        ->and($this->getJson(MENU.'/'.$this->food->id, $this->headers)->json('data.admin_hidden.reason'))->toBe('Misleading photo');
    expect($other)->not->toBeNull();
});

it('counts an admin-hidden food under off, and filters on and off the same way', function () {
    mkFood($this->shop, ['name' => 'Teh']);
    mkFood($this->shop, ['name' => 'Roti', 'is_active' => false]);
    $this->food->forceFill(['admin_hidden_at' => now(), 'admin_hidden_reason' => 'Because'])->save();

    $counts = $this->getJson(MENU, $this->headers)->json('meta.counts');
    $names = fn (string $filter) => $this->getJson(MENU."?filter={$filter}", $this->headers)->json('data.*.name');

    expect($counts)->toMatchArray(['all' => 3, 'on' => 1, 'off' => 2])
        ->and($names('on'))->toBe(['Teh'])->and($names('off'))->toBe(['Nasi Lemak', 'Roti']);
});

it('lets the partner edit an admin-hidden food, and switching it on does not unhide it', function () {
    $this->food->forceFill(['admin_hidden_at' => now(), 'admin_hidden_reason' => 'Because', 'is_active' => false])->save();

    $this->patchJson(MENU.'/'.$this->food->id, ['is_active' => true, 'stock' => 9], $this->headers)->assertOk()
        ->assertJsonPath('data.is_active', true)->assertJsonPath('data.stock', 9)->assertJsonPath('data.admin_hidden.reason', 'Because');

    expect($this->getJson('/api/v1/foods?q=lemak', browseHeaders())->json('data'))->toBe([])
        ->and($this->getJson(MENU, $this->headers)->json('meta.counts.on'))->toBe(0);
});

it('shows admin_hidden on the store only for a shop hidden with a reason', function () {
    $this->getJson('/api/v1/partner/store', $this->headers)->assertOk()->assertJsonPath('data.admin_hidden', null);

    app(Moderation::class)->hide($this->shop, 'Hygiene complaint');
    $this->getJson('/api/v1/partner/store', $this->headers)->assertOk()
        ->assertJsonPath('data.is_active', false)->assertJsonPath('data.admin_hidden', ['reason' => 'Hygiene complaint']);

    $this->shop->forceFill(['unlisted_reason' => null])->save(); // unlisted without a reason: no admin notice
    $this->getJson('/api/v1/partner/store', $this->headers)->assertJsonPath('data.admin_hidden', null);
});

it('lists hidden reviews with hidden.reason, and never counts them', function () {
    $shown = mkRating($this->food, 5, '2026-12-03 10:00:00', 'Great');
    $gone = mkRating($this->food, 1, '2026-12-03 11:00:00', 'Awful', ['hidden_at' => now(), 'hidden_reason' => 'Abusive']);

    $reviews = $this->getJson('/api/v1/partner/reviews', $this->headers)->assertOk()->json('data');
    $dashboard = $this->getJson('/api/v1/partner/dashboard?range=7d', $this->headers)->assertOk();

    expect(array_column($reviews, 'id'))->toBe([$gone->id, $shown->id])
        ->and($reviews[0]['hidden'])->toBe(['reason' => 'Abusive'])->and($reviews[1]['hidden'])->toBeNull()
        ->and(array_column($dashboard->json('data.recent_reviews'), 'id'))->toBe([$shown->id])
        ->and($dashboard->json('data.rating.all_time'))->toEqual(['average' => 5, 'count' => 1])
        ->and($dashboard->json('data.rating.range.count'))->toBe(1);
});
