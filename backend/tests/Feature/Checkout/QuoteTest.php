<?php

use App\Models\Food;
use App\Models\Order;
use App\Models\Payment;

const QUOTE = '/api/v1/checkout/quote';

beforeEach(fn () => freezeAt('10:00:00'));

it('prices a cart in request order', function () {
    $shop = mkOpenShop(['name' => 'Kopi Corner (demo)']);
    $rice = mkFood($shop, ['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 12], ['rice']);
    $tea = mkFood($shop, ['name' => 'Teh Tarik', 'price_sen' => 250, 'stock' => 5], ['drink']);

    $this->postJson(QUOTE, cartBody($shop, [[$tea, 1], [$rice, 2]]), browseHeaders())
        ->assertOk()
        ->assertExactJson(['data' => [
            'merchant' => ['id' => $shop->id, 'name' => 'Kopi Corner (demo)', 'image_url' => null, 'tags' => ['drink', 'rice'], 'is_open_now' => true, 'is_paused' => false, 'paused_until' => null],
            'lines' => [
                ['food_id' => $tea->id, 'name' => 'Teh Tarik', 'unit_price_sen' => 250, 'quantity' => 1, 'line_total_sen' => 250, 'stock' => 5, 'problem' => null],
                ['food_id' => $rice->id, 'name' => 'Nasi Lemak', 'unit_price_sen' => 850, 'quantity' => 2, 'line_total_sen' => 1700, 'stock' => 12, 'problem' => null],
            ],
            'total_sen' => 1950,
            'blocking' => null,
            'can_order' => true,
            'prep_minutes' => 30,
            'slots' => collect(range(0, 46))->map(fn ($i) => ['pickup_at' => now()->setTimezone('Asia/Kuala_Lumpur')->setTime(10, 30)->addMinutes(15 * $i)->toIso8601String(), 'available' => true])->all(), // 10:30 to 22:00
        ]]);
});

it('flags a sold out food and leaves it out of the total', function () {
    $shop = mkOpenShop();
    $good = mkFood($shop, ['price_sen' => 500, 'stock' => 9]);
    $gone = mkFood($shop, ['price_sen' => 250, 'stock' => 0]);

    $data = $this->postJson(QUOTE, cartBody($shop, [[$good, 2], [$gone, 1]]), browseHeaders())->assertOk()->json('data');

    expect($data['lines'][1])->toMatchArray(['problem' => 'sold_out', 'stock' => 0, 'line_total_sen' => 250, 'name' => $gone->name])
        ->and($data['total_sen'])->toBe(1000)
        ->and($data['can_order'])->toBeFalse()
        ->and($data['blocking'])->toBeNull();
});

it('flags insufficient stock with the stock left', function () {
    $shop = mkOpenShop();
    $food = mkFood($shop, ['price_sen' => 400, 'stock' => 3]);

    $line = $this->postJson(QUOTE, cartBody($shop, [[$food, 4]]), browseHeaders())->assertOk()->json('data.lines.0');

    expect($line)->toMatchArray(['problem' => 'insufficient_stock', 'stock' => 3, 'quantity' => 4])
        ->and($this->postJson(QUOTE, cartBody($shop, [[$food, 3]]), browseHeaders())->json('data.can_order'))->toBeTrue(); // exactly the stock is fine
});

it('flags unavailable foods with null name and price', function (Closure $makeFood) {
    $shop = mkOpenShop();
    $food = $makeFood($shop);

    $data = $this->postJson(QUOTE, cartBody($shop, [[$food, 2]]), browseHeaders())->assertOk()->json('data');

    expect($data['lines'][0])->toBe(['food_id' => $food->id, 'name' => null, 'unit_price_sen' => null, 'quantity' => 2, 'line_total_sen' => 0, 'stock' => null, 'problem' => 'unavailable'])
        ->and($data['total_sen'])->toBe(0)
        ->and($data['can_order'])->toBeFalse();
})->with([
    'inactive' => fn ($shop) => mkFood($shop, ['is_active' => false]),
    "another stall's" => fn ($shop) => mkFood(mkOpenShop()),
    'nonexistent' => fn ($shop) => tap(mkFood($shop), fn (Food $f) => $f->delete()),
]);

it('reports merchant_unavailable for an inactive merchant (not 404)', function () {
    $shop = mkOpenShop(['is_active' => false]);
    $food = mkFood($shop);

    $this->postJson(QUOTE, cartBody($shop, [[$food, 1]]), browseHeaders())
        ->assertOk()->assertJsonPath('data.blocking', 'merchant_unavailable')->assertJsonPath('data.can_order', false);
});

it('gives merchant_unavailable precedence over merchant_closed', function () {
    $shop = mkShop(['is_active' => false]); // no hours either
    $food = mkFood($shop);

    $this->postJson(QUOTE, cartBody($shop, [[$food, 1]]), browseHeaders())->assertJsonPath('data.blocking', 'merchant_unavailable');
});

it('reports merchant_closed outside opening hours and without a row for today', function () {
    $closed = mkShop();
    $food = mkFood($closed);
    $this->postJson(QUOTE, cartBody($closed, [[$food, 1]]), browseHeaders())->assertJsonPath('data.blocking', 'merchant_closed');

    freezeAt('22:00:00'); // closes_at is exclusive
    $shop = mkOpenShop();
    $this->postJson(QUOTE, cartBody($shop, [[mkFood($shop), 1]]), browseHeaders())->assertJsonPath('data.blocking', 'merchant_closed');
});

it('reports closing_soon fewer than 30 minutes before closing, not at exactly 30', function (string $time, ?string $blocking) {
    freezeAt($time);
    $shop = mkOpenShop(); // closes 22:00
    $food = mkFood($shop);

    $this->postJson(QUOTE, cartBody($shop, [[$food, 1]]), browseHeaders())
        ->assertOk()->assertJsonPath('data.blocking', $blocking)->assertJsonPath('data.can_order', $blocking === null);
})->with([
    ['21:29:59', null],
    ['21:30:00', null], // exactly 30 minutes left: still allowed
    ['21:30:01', 'closing_soon'],
    ['21:59:59', 'closing_soon'],
]);

it('applies the same cutoff before the break starts', function (string $time, ?string $blocking) {
    freezeAt($time);
    $shop = mkOpenShop([], ['break_starts_at' => '13:00', 'break_ends_at' => '14:00']);
    $food = mkFood($shop);

    $this->postJson(QUOTE, cartBody($shop, [[$food, 1]]), browseHeaders())->assertOk()->assertJsonPath('data.blocking', $blocking);
})->with([
    ['12:29:59', null],
    ['12:30:00', null],
    ['12:30:01', 'closing_soon'],
    ['12:59:59', 'closing_soon'],
    ['13:00:00', 'merchant_closed'], // on break
    ['13:59:59', 'merchant_closed'],
    ['14:00:00', null], // open again, closing is hours away
]);

it('uses the configured cutoff', function () {
    config(['studyfuel.order_cutoff_minutes' => 10]);
    freezeAt('21:45:00');
    $shop = mkOpenShop();

    $this->postJson(QUOTE, cartBody($shop, [[mkFood($shop), 1]]), browseHeaders())->assertJsonPath('data.blocking', null);
});

it('404s an unknown merchant', function () {
    $this->postJson(QUOTE, ['merchant_id' => 999999, 'items' => [['food_id' => 1, 'quantity' => 1]]], browseHeaders())
        ->assertNotFound()->assertJsonPath('code', 'not_found');
});

it('validates the body', function (array $body, string $field) {
    $this->postJson(QUOTE, $body, browseHeaders())->assertUnprocessable()->assertJsonValidationErrors($field);
})->with([
    'no merchant' => [['items' => [['food_id' => 1, 'quantity' => 1]]], 'merchant_id'],
    'merchant not integer' => [['merchant_id' => 'x', 'items' => [['food_id' => 1, 'quantity' => 1]]], 'merchant_id'],
    'no items' => [['merchant_id' => 1], 'items'],
    'empty items' => [['merchant_id' => 1, 'items' => []], 'items'],
    'items not array' => [['merchant_id' => 1, 'items' => 'x'], 'items'],
    'quantity 0' => [['merchant_id' => 1, 'items' => [['food_id' => 1, 'quantity' => 0]]], 'items.0.quantity'],
    'quantity 21' => [['merchant_id' => 1, 'items' => [['food_id' => 1, 'quantity' => 21]]], 'items.0.quantity'],
    'quantity fraction' => [['merchant_id' => 1, 'items' => [['food_id' => 1, 'quantity' => 1.5]]], 'items.0.quantity'],
    'quantity text' => [['merchant_id' => 1, 'items' => [['food_id' => 1, 'quantity' => 'two']]], 'items.0.quantity'],
    'food not integer' => [['merchant_id' => 1, 'items' => [['food_id' => 'a', 'quantity' => 1]]], 'items.0.food_id'],
    'missing quantity' => [['merchant_id' => 1, 'items' => [['food_id' => 1]]], 'items.0.quantity'],
    'duplicate food' => [['merchant_id' => 1, 'items' => [['food_id' => 5, 'quantity' => 1], ['food_id' => 5, 'quantity' => 2]]], 'items.1.food_id'],
    'more than 20 lines' => [['merchant_id' => 1, 'items' => array_map(fn ($i) => ['food_id' => $i, 'quantity' => 1], range(1, 21))], 'items'],
]);

it('accepts 20 lines of quantity 20', function () {
    $shop = mkOpenShop();
    $lines = array_map(fn () => [mkFood($shop, ['stock' => 20]), 20], range(1, 20));

    $this->postJson(QUOTE, cartBody($shop, $lines), browseHeaders())->assertOk()->assertJsonPath('data.can_order', true);
});

it('never writes anything', function () {
    $shop = mkOpenShop();
    $food = mkFood($shop, ['stock' => 5]);

    $this->postJson(QUOTE, cartBody($shop, [[$food, 2]]), browseHeaders())->assertOk();

    expect(Order::count())->toBe(0)->and(Payment::count())->toBe(0)->and($food->fresh()->stock)->toBe(5);
});
