<?php

use App\Enums\OrderStatus;
use App\Models\Food;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\User;
use Illuminate\Support\Facades\DB;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->student = User::factory()->create();
    $this->headers = bearer($this->student);
});

it('requires a valid scope', function (?string $scope) {
    $this->getJson('/api/v1/orders'.($scope === null ? '' : "?scope={$scope}"), $this->headers)
        ->assertUnprocessable()->assertJsonValidationErrors('scope');
})->with([null, '', 'all', 'ACTIVE', 'paid']);

it('lists only active orders, oldest paid first, ties by id', function () {
    $late = mkOrder($this->student, OrderStatus::Ready, ['paid_at' => now()->subMinutes(5)]);
    $oldB = mkOrder($this->student, OrderStatus::Paid, ['paid_at' => now()->subMinutes(30)]);
    $oldA = mkOrder($this->student, OrderStatus::Preparing, ['paid_at' => now()->subMinutes(30)]);
    mkOrder($this->student, OrderStatus::Collected);

    $this->getJson('/api/v1/orders?scope=active', $this->headers)->assertOk()
        ->assertJsonPath('meta.total', 3)
        ->assertJsonPath('data.*.id', [$oldB->id, $oldA->id, $late->id]);
});

it('lists history newest collected first, ties by id desc', function () {
    $old = mkOrder($this->student, OrderStatus::Collected, ['collected_at' => now()->subDay()]);
    $tieLow = mkOrder($this->student, OrderStatus::Collected, ['collected_at' => now()->subHour()]);
    $tieHigh = mkOrder($this->student, OrderStatus::Collected, ['collected_at' => now()->subHour()]);
    mkOrder($this->student, OrderStatus::Ready);

    $this->getJson('/api/v1/orders?scope=history', $this->headers)->assertOk()
        ->assertJsonPath('data.*.id', [$tieHigh->id, $tieLow->id, $old->id]);
});

it('never lists unpaid orders, nor another student\'s', function (OrderStatus $status) {
    mkOrder($this->student, $status);
    mkOrder(User::factory()->create(), OrderStatus::Paid);
    mkOrder(User::factory()->create(), OrderStatus::Collected);

    foreach (['active', 'history'] as $scope) {
        $this->getJson("/api/v1/orders?scope={$scope}", $this->headers)->assertOk()->assertJsonCount(0, 'data');
    }
})->with([OrderStatus::PendingPayment, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Failed]);

it('pages 15 at a time', function () {
    foreach (range(1, 16) as $i) {
        mkOrder($this->student, OrderStatus::Paid);
    }

    $this->getJson('/api/v1/orders?scope=active', $this->headers)->assertOk()
        ->assertJsonCount(15, 'data')->assertJsonPath('meta.per_page', 15)->assertJsonPath('meta.last_page', 2)
        ->assertJsonStructure(['data', 'meta', 'links']);
    $this->getJson('/api/v1/orders?scope=active&page=2', $this->headers)->assertOk()->assertJsonCount(1, 'data');
});

it('shapes a row per the contract', function () {
    $shop = mkShop(['name' => 'Kopi Corner (demo)']);
    $order = Order::factory()->status(OrderStatus::Ready)->create([
        'user_id' => $this->student->id, 'merchant_id' => $shop->id, 'total_sen' => 1950, 'paid_at' => now()->subMinutes(10),
    ]);
    foreach ([['Nasi Lemak Ayam', 2], ['Teh Tarik', 1]] as [$name, $qty]) {
        OrderItem::factory()->create(['order_id' => $order->id, 'food_id' => mkFood($shop)->id, 'name' => $name, 'quantity' => $qty]);
    }

    expect($this->getJson('/api/v1/orders?scope=active', $this->headers)->assertOk()->json('data'))->toBe([[
        'id' => $order->id, 'code' => $order->code, 'status' => 'ready',
        'merchant' => ['id' => $shop->id, 'name' => 'Kopi Corner (demo)'],
        'items_summary' => '2× Nasi Lemak Ayam, 1× Teh Tarik', 'item_count' => 3, 'total_sen' => 1950,
        'paid_at' => '2026-11-30T09:50:00+08:00', 'pickup_at' => null, 'ready_at' => '2026-11-30T10:20:00+08:00', 'collected_at' => null, 'refund' => null,
    ]]);
});

it('cuts the summary to 3 lines plus "+N more"', function () {
    $order = mkOrder($this->student);
    foreach (['B', 'C', 'D', 'E'] as $name) {
        OrderItem::factory()->create(['order_id' => $order->id, 'food_id' => Food::factory()->create(['merchant_id' => $order->merchant_id])->id, 'name' => $name, 'quantity' => 1]);
    }
    $first = lineOf($order);

    $this->getJson('/api/v1/orders?scope=active', $this->headers)->assertOk()
        ->assertJsonPath('data.0.items_summary', "2× {$first->name}, 1× B, 1× C +2 more")
        ->assertJsonPath('data.0.item_count', 6);
});

it('runs a constant number of queries however many orders there are', function () {
    $count = function () {
        DB::flushQueryLog();
        DB::enableQueryLog();
        $this->getJson('/api/v1/orders?scope=active', $this->headers)->assertOk();
        $n = count(DB::getQueryLog());
        DB::disableQueryLog();

        return $n;
    };
    foreach (range(1, 2) as $i) {
        mkOrder($this->student);
    }
    $count(); // the first call with a token also touches its last_used_at
    $few = $count();
    foreach (range(1, 6) as $i) {
        mkOrder($this->student);
    }

    expect($count())->toBe($few);
});
