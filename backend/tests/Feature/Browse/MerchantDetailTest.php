<?php

use App\Models\MerchantHour;
use Carbon\CarbonImmutable;

it('returns the full Merchant resource', function () {
    $this->travelTo(CarbonImmutable::parse('2026-11-30 10:00:00', 'Asia/Kuala_Lumpur'));
    $shop = mkShop([
        'name' => 'Kopi Corner (demo)', 'description' => 'Coffee.', 'address' => 'Block B, ground floor',
        'phone' => '+60312345678', 'email' => 'kopi@example.test',
    ]);
    MerchantHour::factory()->create(['merchant_id' => $shop->id, 'weekday' => 1, 'opens_at' => '08:00:00', 'closes_at' => '17:00:00', 'break_starts_at' => '13:00:00', 'break_ends_at' => '14:00:00']);
    mkFood($shop, [], ['coffee']);

    $this->getJson("/api/v1/merchants/{$shop->id}", browseHeaders())
        ->assertOk()
        ->assertExactJson(['data' => [
            'id' => $shop->id,
            'name' => 'Kopi Corner (demo)',
            'image_url' => null,
            'tags' => ['coffee'],
            'is_open_now' => true,
            'is_paused' => false,
            'paused_until' => null,
            'description' => 'Coffee.',
            'address' => 'Block B, ground floor',
            'phone' => '+60312345678',
            'email' => 'kopi@example.test',
            'hours' => [[
                'weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '17:00',
                'break_starts_at' => '13:00', 'break_ends_at' => '14:00',
            ]],
        ]]);
});

it('orders hours by weekday and uses null for a missing break', function () {
    $shop = mkShop();
    foreach ([5, 1, 3] as $weekday) { // inserted out of order
        MerchantHour::factory()->create(['merchant_id' => $shop->id, 'weekday' => $weekday]);
    }

    $hours = $this->getJson("/api/v1/merchants/{$shop->id}", browseHeaders())->assertOk()->json('data.hours');

    expect(array_column($hours, 'weekday'))->toBe([1, 3, 5])
        ->and($hours[0])->toBe([
            'weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '17:00',
            'break_starts_at' => null, 'break_ends_at' => null,
        ]);
});

it('lists no hours for a shop that never opens', function () {
    $shop = mkShop();

    $this->getJson("/api/v1/merchants/{$shop->id}", browseHeaders())
        ->assertJsonPath('data.hours', [])
        ->assertJsonPath('data.is_open_now', false);
});

it('returns 404 not_found for a missing merchant', function () {
    $this->getJson('/api/v1/merchants/999999', browseHeaders())
        ->assertNotFound()
        ->assertExactJson(['message' => 'Not found.', 'code' => 'not_found']);
});

it('returns 404 not_found for an inactive merchant', function () {
    $shop = mkShop(['is_active' => false]);

    $this->getJson("/api/v1/merchants/{$shop->id}", browseHeaders())
        ->assertNotFound()->assertJsonPath('code', 'not_found');
});

it('returns 404 not_found for a non-numeric or oversized id', function (string $id) {
    $this->getJson("/api/v1/merchants/{$id}", browseHeaders())
        ->assertNotFound()->assertJsonPath('code', 'not_found');
})->with(['abc', '1.5', '-1', '99999999999999999999999']);
