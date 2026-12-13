<?php

use App\Models\Food;
use App\Models\Merchant;
use App\Models\User;

// A NUL byte would be stored cut at the NUL (PF-P2-MENU-012, PF-P3-STOR-003); every free-text field refuses control characters instead.

it('rejects NUL and control characters in food name and description, and stores nothing', function (string $field, string $value) {
    $shop = mkShop();
    $headers = bearer($shop->user);

    $this->postJson('/api/v1/partner/foods', ['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 3, $field => $value], $headers)
        ->assertUnprocessable()->assertJsonValidationErrors($field);
    expect(Food::count())->toBe(0);

    $food = mkFood($shop, ['name' => 'Roti Canai', 'description' => 'Plain']);
    $this->patchJson("/api/v1/partner/foods/{$food->id}", [$field => $value], $headers)
        ->assertUnprocessable()->assertJsonValidationErrors($field);
    expect($food->fresh()->only('name', 'description'))->toBe(['name' => 'Roti Canai', 'description' => 'Plain']);
})->with([
    'name NUL' => ['name', "Nasi\0Lemak"],
    'name newline' => ['name', "Nasi\nLemak"],
    'description NUL' => ['description', "Spicy\0 rice"],
    'description bell' => ['description', "Spicy\x07 rice"],
]);

it('allows newlines in a food description', function () {
    $this->postJson('/api/v1/partner/foods', ['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 3, 'description' => "Line one\r\nLine two\tend"], bearer(mkShop()->user))
        ->assertCreated();
});

it('rejects NUL and control characters in shop name, description and address, and changes nothing', function (string $field, string $value) {
    $shop = mkShop(['name' => 'Kopi Corner (demo)', 'description' => 'Old', 'address' => 'Block A']);

    $this->patchJson('/api/v1/partner/store', [$field => $value], bearer($shop->user))
        ->assertUnprocessable()->assertJsonValidationErrors($field);
    expect($shop->fresh()->only('name', 'description', 'address'))->toBe(['name' => 'Kopi Corner (demo)', 'description' => 'Old', 'address' => 'Block A']);
})->with([
    'name NUL' => ['name', "Kopi\0Corner"],
    'description NUL' => ['description', "Hot\0 coffee"],
    'address NUL' => ['address', "Block\0A"],
    'address newline' => ['address', "Block\nA"],
]);

it('allows newlines in a shop description', function () {
    $this->patchJson('/api/v1/partner/store', ['description' => "Open daily\nHalal"], bearer(mkShop()->user))->assertOk();
});

it('rejects NUL in register name and device name, and creates no account', function (string $field) {
    $this->postJson(AUTH.'/register', registerBody([$field => "Aina\0Rahman"]))
        ->assertUnprocessable()->assertJsonValidationErrors($field);
    expect(User::count())->toBe(0);
})->with(['name', 'device_name']);

it('rejects NUL in login device name', function () {
    $user = User::factory()->create();

    $this->postJson(AUTH.'/login', ['email' => $user->email, 'password' => 'password', 'device_name' => "x\0y"])
        ->assertUnprocessable()->assertJsonValidationErrors('device_name');
});

it('rejects NUL in the profile name and keeps the old one', function () {
    $user = User::factory()->create(['name' => 'Aina']);

    $this->patchJson('/api/v1/me', ['name' => "Ai\0na"], bearer($user))->assertUnprocessable()->assertJsonValidationErrors('name');
    expect($user->fresh()->name)->toBe('Aina');
});

it('rejects NUL and other control characters in the browse search text', function (string $q) {
    $this->getJson('/api/v1/foods?q='.urlencode($q), bearer(User::factory()->create()))
        ->assertUnprocessable()->assertJsonValidationErrors('q');
})->with(['NUL' => ["na\0si"], 'bell' => ["na\x07si"], 'DEL' => ["na\x7Fsi"]]);

// SF-P1-CORE-041: a pasted tab/CR/LF is whitespace in a search box, not an error.
it('searches a tab, CR or LF in q like a space', function (string $q) {
    $shop = mkShop();
    mkFood($shop, ['name' => 'Nasi Lemak']);
    mkFood($shop, ['name' => 'Roti Canai']);
    $headers = bearer(User::factory()->create());
    $ids = fn (string $term) => collect($this->getJson('/api/v1/foods?q='.urlencode($term), $headers)->assertOk()->json('data'))->pluck('id')->all();

    expect($ids($q))->not->toBeEmpty()->toBe($ids('nasi lemak'));
})->with(['tab' => ["nasi\tlemak"], 'CR' => ["nasi\rlemak"], 'LF' => ["nasi\nlemak"], 'edges' => ["\tnasi lemak\n"]]);
