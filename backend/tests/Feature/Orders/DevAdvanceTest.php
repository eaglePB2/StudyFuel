<?php

use App\Enums\OrderStatus;
use App\Models\User;
use Illuminate\Support\Facades\Artisan;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->student = User::factory()->create();
});

it('is registered in the testing environment', function () {
    expect(array_keys(Artisan::all()))->toContain('orders:dev-advance');
});

it('moves a paid order one step and stamps it', function () {
    $order = mkOrder($this->student);
    $this->travel(5)->minutes();

    $this->artisan('orders:dev-advance', ['code' => $order->code, 'status' => 'preparing'])->assertSuccessful();

    $order->refresh();
    expect($order->status)->toBe(OrderStatus::Preparing)
        ->and($order->preparing_at->toDateTimeString())->toBe(now()->toDateTimeString())
        ->and($order->marked_ready_at)->toBeNull()->and($order->collected_at)->toBeNull();
});

it('jumps several steps and stamps every skipped one', function () {
    $order = mkOrder($this->student);
    $this->travel(5)->minutes();

    $this->artisan('orders:dev-advance', ['code' => $order->code, 'status' => 'collected'])->assertSuccessful();

    $order->refresh();
    $now = now()->toDateTimeString();
    expect($order->status)->toBe(OrderStatus::Collected)
        ->and([$order->preparing_at, $order->marked_ready_at, $order->collected_at])->each->not->toBeNull()
        ->and($order->collected_at->toDateTimeString())->toBe($now)
        ->and($order->paid_at->lt($order->collected_at))->toBeTrue(); // paid_at untouched
});

it('walks the chain one step at a time', function () {
    $order = mkOrder($this->student);

    foreach (['preparing', 'ready', 'collected'] as $status) {
        $this->artisan('orders:dev-advance', ['code' => $order->code, 'status' => $status])->assertSuccessful();
    }

    expect($order->fresh()->status)->toBe(OrderStatus::Collected);
});

it('refuses same, backwards and out-of-chain moves', function (OrderStatus $from, string $to) {
    $order = mkOrder($this->student, $from);

    $this->artisan('orders:dev-advance', ['code' => $order->code, 'status' => $to])->assertFailed();

    expect($order->fresh()->status)->toBe($from);
})->with([
    [OrderStatus::Ready, 'ready'], [OrderStatus::Ready, 'preparing'], [OrderStatus::Collected, 'ready'],
    [OrderStatus::Paid, 'paid'], [OrderStatus::Paid, 'failed'], [OrderStatus::Paid, 'pending_payment'],
    [OrderStatus::Paid, 'bogus'], [OrderStatus::Paid, ''],
]);

it('refuses orders that were never paid', function (OrderStatus $status) {
    $order = mkOrder($this->student, $status);

    $this->artisan('orders:dev-advance', ['code' => $order->code, 'status' => 'preparing'])->assertFailed();

    expect($order->fresh()->status)->toBe($status);
})->with([OrderStatus::PendingPayment, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Failed]);

it('refuses an unknown code', function () {
    $this->artisan('orders:dev-advance', ['code' => 'SF-NOPE00', 'status' => 'preparing'])
        ->expectsOutputToContain('No order with that code')->assertFailed();
});
