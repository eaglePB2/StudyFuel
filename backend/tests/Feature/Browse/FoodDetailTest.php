<?php

use App\Models\MerchantHour;
use Carbon\CarbonImmutable;

it('returns the full Food resource with a MerchantSummary', function () {
    $this->travelTo(CarbonImmutable::parse('2026-11-30 10:00:00', 'Asia/Kuala_Lumpur'));
    $shop = mkShop(['name' => 'Kopi Corner (demo)']);
    MerchantHour::factory()->create(['merchant_id' => $shop->id, 'weekday' => 1]);
    mkFood($shop, [], ['coffee']); // another food of the shop adds a shop-level tag
    $food = mkFood($shop, [
        'name' => 'Nasi Lemak Ayam', 'description' => 'With sambal.', 'price_sen' => 850, 'stock' => 7,
        'rating_average' => 4.5, 'rating_count' => 12,
    ], ['spicy', 'rice']);

    $this->getJson("/api/v1/foods/{$food->id}", browseHeaders())
        ->assertOk()
        ->assertExactJson(['data' => [
            'id' => $food->id,
            'name' => 'Nasi Lemak Ayam',
            'price_sen' => 850,
            'image_url' => null,
            'available' => true,
            'rating' => ['average' => 4.5, 'count' => 12],
            'description' => 'With sambal.',
            'tags' => ['rice', 'spicy'],
            'stock' => 7,
            'merchant' => [
                'id' => $shop->id,
                'name' => 'Kopi Corner (demo)',
                'image_url' => null,
                'tags' => ['coffee', 'rice', 'spicy'],
                'is_open_now' => true,
                'is_paused' => false,
                'paused_until' => null,
            ],
        ]]);
});

it('shows a sold-out food as unavailable with a null rating', function () {
    $food = mkFood(mkShop(), ['stock' => 0]);

    $this->getJson("/api/v1/foods/{$food->id}", browseHeaders())->assertOk()
        ->assertJsonPath('data.available', false)
        ->assertJsonPath('data.stock', 0)
        ->assertJsonPath('data.rating', null)
        ->assertJsonPath('data.tags', []);
});

it('reports the merchant as closed when it is', function () {
    $food = mkFood(mkShop());

    $this->getJson("/api/v1/foods/{$food->id}", browseHeaders())->assertJsonPath('data.merchant.is_open_now', false);
});

it('returns 404 not_found for a missing food', function () {
    $this->getJson('/api/v1/foods/999999', browseHeaders())
        ->assertNotFound()->assertExactJson(['message' => 'Not found.', 'code' => 'not_found']);
});

it('returns 404 not_found for an inactive food', function () {
    $food = mkFood(mkShop(), ['is_active' => false]);

    $this->getJson("/api/v1/foods/{$food->id}", browseHeaders())->assertNotFound()->assertJsonPath('code', 'not_found');
});

it('returns 404 not_found for the food of an inactive merchant', function () {
    $food = mkFood(mkShop(['is_active' => false]));

    $this->getJson("/api/v1/foods/{$food->id}", browseHeaders())->assertNotFound()->assertJsonPath('code', 'not_found');
});

it('returns 404 not_found for a non-numeric id', function () {
    $this->getJson('/api/v1/foods/abc', browseHeaders())->assertNotFound()->assertJsonPath('code', 'not_found');
});

it('returns the not_found JSON for any unknown api route', function () {
    $this->getJson('/api/v1/nothing-here', browseHeaders())
        ->assertNotFound()->assertExactJson(['message' => 'Not found.', 'code' => 'not_found']);
});
