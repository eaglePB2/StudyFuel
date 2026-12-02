<?php

use App\Enums\OrderStatus;
use App\Models\Food;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use Symfony\Component\Process\Process;

// Plain post(): no Accept header, no auth, no CSRF token.
function demoOrder(mixed $email)
{
    return test()->postJson('/dev/partner/demo-order', ['merchant_email' => $email], ['Accept' => 'text/html']);
}

it('creates a paid order the stall can hand over by its token', function () {
    $shop = mkShop();
    $food = mkFood($shop, ['stock' => 5, 'price_sen' => 700]);
    mkFood($shop, ['is_active' => false]);

    $data = demoOrder($shop->user->email)->assertCreated()->assertJsonStructure(['data' => ['id', 'code', 'pickup_token']])->json('data');

    $order = Order::findOrFail($data['id']);
    expect($order->status)->toBe(OrderStatus::Paid)->and($order->merchant_id)->toBe($shop->id)
        ->and($order->pickup_token)->toBe($data['pickup_token'])->and($order->paid_at)->not->toBeNull()
        ->and($order->items)->toHaveCount(1)->and($order->items[0]->food_id)->toBe($food->id)
        ->and($order->items[0]->unit_price_sen)->toBe(700)->and($order->total_sen)->toBe(700)
        ->and(Payment::count())->toBe(0)->and($food->fresh()->stock)->toBe(5)
        ->and($order->user->email)->toBe('demo-student@studyfuel.test')->and($order->user->email_verified_at)->not->toBeNull();

    $this->postJson('/api/v1/partner/handover', ['pickup_token' => $data['pickup_token']], bearer($shop->user))->assertOk()
        ->assertJsonPath('data.code', $data['code']);
});

it('reuses the demo student and takes at most two foods', function () {
    $shop = mkShop();
    foreach (range(1, 3) as $i) {
        mkFood($shop);
    }

    demoOrder($shop->user->email)->assertCreated();
    $second = demoOrder(strtoupper($shop->user->email))->assertCreated()->json('data.id');

    expect(User::where('email', 'demo-student@studyfuel.test')->count())->toBe(1)
        ->and(Order::findOrFail($second)->items)->toHaveCount(2);
});

it('404s an unknown merchant or a user without a shop', function (mixed $email) {
    demoOrder($email)->assertNotFound()->assertJsonPath('code', 'not_found');
})->with(['nobody@studyfuel.test', 'demo-student@studyfuel.test']);

it('422s a shop without visible food, and a missing email', function () {
    $shop = mkShop();
    mkFood($shop, ['is_active' => false]);
    $closed = mkShop(['is_active' => false]);
    mkFood($closed);

    foreach ([$shop, $closed] as $s) {
        demoOrder($s->user->email)->assertUnprocessable()->assertJsonPath('errors.merchant_email.0', 'The shop has no visible food.');
    }
    demoOrder(null)->assertUnprocessable()->assertJsonValidationErrors('merchant_email');
    demoOrder(['a'])->assertUnprocessable();
    expect(Order::count())->toBe(0)->and(Food::count())->toBe(2);
});

it('is routed only in local and testing', function (string $env, bool $present) {
    $process = new Process([PHP_BINARY, 'artisan', 'route:list', '--path=dev/partner', '--json'], base_path(), ['APP_ENV' => $env]);
    $process->mustRun();

    expect(str_contains($process->getOutput(), 'demo-order'))->toBe($present);
})->with([['production', false], ['local', true], ['testing', true]]);
