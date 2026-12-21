<?php

use App\Enums\OrderStatus;
use App\Models\FoodRating;
use App\Models\Order;
use App\Models\User;
use App\Providers\AppServiceProvider;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->student = User::factory()->create();
});

// Plain post(): no Accept header, no auth, no CSRF token.
function advance(string $code, mixed $status)
{
    return test()->postJson("/dev/orders/{$code}/advance", ['status' => $status], ['Accept' => 'text/html']);
}

it('moves a paid order forward and returns only code and status', function (string $to) {
    $order = mkOrder($this->student);

    advance($order->code, $to)->assertOk()->assertExactJson(['data' => ['code' => $order->code, 'status' => $to]]);

    expect($order->fresh()->status->value)->toBe($to);
})->with(['preparing', 'ready', 'collected']);

it('walks the chain one step at a time', function () {
    $order = mkOrder($this->student);

    foreach (['preparing', 'ready', 'collected'] as $status) {
        advance($order->code, $status)->assertOk();
    }

    expect($order->fresh()->status)->toBe(OrderStatus::Collected);
});

it('stamps every skipped step on a jump', function () {
    $order = mkOrder($this->student);
    $this->travel(5)->minutes();

    advance($order->code, 'collected')->assertOk();

    $order->refresh();
    expect([$order->preparing_at, $order->marked_ready_at, $order->collected_at])->each->not->toBeNull()
        ->and($order->collected_at->toDateTimeString())->toBe(now()->toDateTimeString());
});

it('refuses same and backwards moves with invalid_transition', function (OrderStatus $from, string $to) {
    $order = mkOrder($this->student, $from);

    advance($order->code, $to)->assertStatus(422)->assertJsonPath('code', 'invalid_transition');

    expect($order->fresh()->status)->toBe($from);
})->with([
    [OrderStatus::Ready, 'ready'], [OrderStatus::Ready, 'preparing'], [OrderStatus::Collected, 'ready'],
    [OrderStatus::Paid, 'paid'],
]);

it('refuses orders that were never paid', function (OrderStatus $status) {
    $order = mkOrder($this->student, $status);

    advance($order->code, 'preparing')->assertStatus(422)->assertJsonPath('code', 'invalid_transition');

    expect($order->fresh()->status)->toBe($status);
})->with([OrderStatus::PendingPayment, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Failed]);

it('refuses a missing or invalid status', function (mixed $status) {
    $order = mkOrder($this->student);

    advance($order->code, $status)->assertStatus(422)->assertJsonPath('code', 'invalid_transition');

    expect($order->fresh()->status)->toBe(OrderStatus::Paid);
})->with([null, '', 'bogus', 'failed', 'pending_payment', [['ready']]]);

it('404s an unknown code as JSON', function () {
    advance('SF-ABCD22', 'preparing')->assertNotFound()->assertJsonPath('code', 'not_found');
});

it('forgets an order with its lines and rating, and 404s it afterwards', function () {
    $order = mkOrder($this->student);
    $rating = FoodRating::factory()->forItem($order->items()->firstOrFail())->create(['stars' => 5, 'comment' => 'Crispy']);
    $other = mkOrder($this->student);
    $food = $rating->food;
    $food->refreshRating();
    expect($food->fresh()->rating_count)->toBe(1);

    test()->deleteJson("/dev/orders/{$order->code}", [], ['Accept' => 'text/html'])->assertOk()->assertExactJson(['data' => ['code' => $order->code]]);

    expect(Order::find($order->id))->toBeNull()
        ->and(FoodRating::find($rating->id))->toBeNull()
        ->and($order->items()->count())->toBe(0)
        ->and($food->fresh()->rating_count)->toBe(0)
        ->and(Order::find($other->id))->not->toBeNull();
    test()->deleteJson("/dev/orders/{$order->code}", [], ['Accept' => 'text/html'])->assertNotFound()->assertJsonPath('code', 'not_found');
});

it('has no route for a malformed code', function () {
    advance('nope', 'preparing')->assertNotFound();
});

it('is guarded by the same predicate as the dev command', function () {
    expect(AppServiceProvider::devCommandsEnabled('local'))->toBeTrue()
        ->and(AppServiceProvider::devCommandsEnabled('production'))->toBeFalse();
});

it('is routed only in local and testing', function (string $env, bool $present) {
    expect(webRoutedIn($env, 'dev/orders'))->toBe($present);
})->with([['production', false], ['local', true], ['testing', true]]);
