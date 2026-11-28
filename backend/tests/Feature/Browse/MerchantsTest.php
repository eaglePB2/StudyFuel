<?php

use App\Models\Merchant;
use App\Models\MerchantHour;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

const MERCHANTS = '/api/v1/merchants';

/** Monday 2026-11-30 10:00 in Kuala Lumpur. */
function mondayMorning(): CarbonImmutable
{
    return CarbonImmutable::parse('2026-11-30 10:00:00', 'Asia/Kuala_Lumpur');
}

function openMondays(Merchant $shop, array $override = []): void
{
    MerchantHour::factory()->create(['merchant_id' => $shop->id, 'weekday' => 1] + $override);
}

it('lists visible merchants with the MerchantSummary shape', function () {
    $this->travelTo(mondayMorning());
    $shop = mkShop(['name' => 'Kopi Corner (demo)']);
    openMondays($shop);
    mkFood($shop, [], ['coffee', 'breakfast']);

    $this->getJson(MERCHANTS, browseHeaders())
        ->assertOk()
        ->assertExactJson(['data' => [[
            'id' => $shop->id,
            'name' => 'Kopi Corner (demo)',
            'image_url' => null,
            'tags' => ['breakfast', 'coffee'],
            'is_open_now' => true,
        ]]]);
});

it('hides inactive merchants', function () {
    mkShop(['name' => 'Visible']);
    mkShop(['name' => 'Hidden', 'is_active' => false]);

    $this->getJson(MERCHANTS, browseHeaders())->assertOk()
        ->assertJsonCount(1, 'data')
        ->assertJsonPath('data.0.name', 'Visible');
});

it('orders open-now first, then name case-insensitively', function () {
    $this->travelTo(mondayMorning());
    $zed = mkShop(['name' => 'Zed']);
    $alpha = mkShop(['name' => 'alpha']);
    $beta = mkShop(['name' => 'Beta']);
    $gamma = mkShop(['name' => 'gamma']);
    openMondays($zed);
    openMondays($beta);
    openMondays($alpha, ['opens_at' => '18:00', 'closes_at' => '20:00']); // later today: closed now
    // gamma: no row at all

    $this->getJson(MERCHANTS, browseHeaders())->assertOk()
        ->assertJsonPath('data.*.name', ['Beta', 'Zed', 'alpha', 'gamma'])
        ->assertJsonPath('data.*.is_open_now', [true, true, false, false]);
});

it('computes is_open_now from the test clock in the campus timezone', function () {
    $shop = mkShop();
    openMondays($shop, ['break_starts_at' => '12:00', 'break_ends_at' => '14:00']);
    $headers = browseHeaders();

    foreach ([
        '2026-11-30 09:59:59' => true,
        '2026-11-30 12:00:00' => false, // break starts
        '2026-11-30 14:00:00' => true,  // break ends
        '2026-11-30 17:00:00' => false, // closes
        '2026-12-01 10:00:00' => false, // Tuesday: no row
    ] as $local => $open) {
        $this->travelTo(CarbonImmutable::parse($local, 'Asia/Kuala_Lumpur'));
        $this->getJson(MERCHANTS, $headers)->assertJsonPath('data.0.is_open_now', $open);
    }

    // An instant given in UTC still follows the campus clock: 02:00 UTC = Monday 10:00 in Kuala Lumpur.
    $this->travelTo(CarbonImmutable::parse('2026-11-30 02:00:00', 'UTC'));
    $this->getJson(MERCHANTS, $headers)->assertJsonPath('data.0.is_open_now', true);
});

it('derives tags from active foods only, distinct and sorted', function () {
    $shop = mkShop();
    mkFood($shop, [], ['rice', 'chicken']);
    mkFood($shop, [], ['rice', 'spicy']);
    mkFood($shop, ['is_active' => false], ['dessert']);

    $this->getJson(MERCHANTS, browseHeaders())->assertOk()
        ->assertJsonPath('data.0.tags', ['chicken', 'rice', 'spicy']);
});

it('returns an empty tag list for a shop without food', function () {
    mkShop();

    $this->getJson(MERCHANTS, browseHeaders())->assertJsonPath('data.0.tags', []);
});

it('returns an empty list when there are no merchants', function () {
    $this->getJson(MERCHANTS, browseHeaders())->assertOk()->assertExactJson(['data' => []]);
});

it('gives an absolute image_url when image_path is set', function () {
    Storage::fake('public', ['url' => 'http://localhost:8000/storage']); // same shape as config/filesystems.php
    $shop = mkShop(['image_path' => 'merchants/kopi.jpg']);

    $url = $this->getJson(MERCHANTS, browseHeaders())->json('data.0.image_url');

    expect($url)->toBe('http://localhost:8000/storage/merchants/kopi.jpg');
    expect($shop->image_path)->not->toBeNull();
});

it('uses the same number of queries for 2 and 8 merchants', function () {
    $headers = browseHeaders();
    $this->getJson(MERCHANTS, $headers)->assertOk(); // warm-up: the first request also touches the token's last_used_at

    $count = function () use ($headers): int {
        // Sanctum skips the last_used_at UPDATE when the previous request fell in the same wall-clock second.
        // Advance the clock so every measured request deterministically includes that token touch.
        $this->travel(2)->seconds();
        DB::flushQueryLog();
        DB::enableQueryLog();
        $this->getJson(MERCHANTS, $headers)->assertOk();
        $n = count(DB::getQueryLog());
        DB::disableQueryLog();

        return $n;
    };
    $seed = function (int $n) {
        foreach (range(1, $n) as $_) {
            $shop = mkShop();
            openMondays($shop);
            mkFood($shop, [], ['rice', 'spicy']);
            mkFood($shop, [], ['noodles']);
        }
    };

    $seed(2);
    $few = $count();
    $seed(6);
    $many = $count();

    expect($many)->toBe($few)->and($many)->toBeLessThanOrEqual(15);
});
