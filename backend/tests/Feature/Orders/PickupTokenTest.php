<?php

use App\Enums\OrderStatus;
use App\Models\Order;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;

/** A pending order made through the API and approved on the fake PayPal page. @return array{int, array} */
function approvedOrder(object $test): array
{
    $shop = mkOpenShop();
    $food = mkFood($shop, ['stock' => 5]);
    $headers = bearer(User::factory()->create());
    $id = $test->postJson('/api/v1/orders', cartBody($shop, [[$food, 1]]), $headers)->assertCreated()->json('data.id');
    approveFakePayment($id);

    return [$id, $headers];
}

beforeEach(fn () => freezeAt('10:00:00'));

it('mints a 43-char base64url token on capture and keeps it on re-capture', function () {
    [$id, $headers] = approvedOrder($this);
    expect(Order::find($id)->pickup_token)->toBeNull();

    $token = $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->json('data.pickup_token');
    expect($token)->toMatch('/^[A-Za-z0-9_-]{43}$/')->and(Order::find($id)->pickup_token)->toBe($token);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.pickup_token', $token);
    expect(Order::find($id)->pickup_token)->toBe($token);
});

it('keeps answering 200 to a capture once the stall has moved the order on', function () {
    [$id, $headers] = approvedOrder($this);
    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk();
    Order::find($id)->advanceTo(OrderStatus::Preparing);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'preparing');
});

it('gives unique tokens', function () {
    expect(Order::newPickupToken())->not->toBe(Order::newPickupToken());
});

it('refuses a paid-or-later order without a token (DB rule)', function () {
    $order = Order::factory()->create();

    expect(fn () => $order->update(['status' => OrderStatus::Paid, 'paid_at' => now()]))->toThrow(QueryException::class);
});

it('backfills a token for orders paid before the migration', function () {
    $order = Order::factory()->create();
    $migration = require database_path('migrations/2026_12_01_100000_add_order_pickup_and_food_ratings.php');

    // Roll back to the P4 schema, make a legacy paid order, roll forward: up() must backfill it.
    $migration->down();
    DB::table('orders')->where('id', $order->id)->update(['status' => 'paid', 'paid_at' => now()]);
    $migration->up();

    expect(Order::find($order->id)->pickup_token)->toMatch('/^[A-Za-z0-9_-]{43}$/');
});

it('backfills every legacy paid order, past one chunk', function () {
    $seed = Order::factory()->create();
    $migration = require database_path('migrations/2026_12_01_100000_add_order_pickup_and_food_ratings.php');
    $migration->down();

    $rows = collect(range(1, 2500))->map(fn ($i) => [
        'code' => sprintf('LG-%06d', $i), 'user_id' => $seed->user_id, 'merchant_id' => $seed->merchant_id,
        'status' => 'paid', 'total_sen' => 1000, 'expires_at' => now(), 'paid_at' => now(),
        'created_at' => now(), 'updated_at' => now(),
    ]);
    $rows->chunk(500)->each(fn ($chunk) => DB::table('orders')->insert($chunk->all()));
    $migration->up();

    $tokens = DB::table('orders')->where('status', 'paid')->pluck('pickup_token');
    expect($tokens)->toHaveCount(2500)
        ->and($tokens->filter(fn ($t) => ! is_string($t) || strlen($t) !== 43))->toBeEmpty()
        ->and($tokens->unique())->toHaveCount(2500);
});
