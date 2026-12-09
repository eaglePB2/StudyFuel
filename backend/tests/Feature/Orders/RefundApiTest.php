<?php

use App\Enums\OrderStatus;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\User;
use Illuminate\Support\Facades\DB;

beforeEach(function () {
    salesNow();
    $this->student = User::factory()->create();
    $this->shop = mkShop();
    $this->food = mkFood($this->shop, ['price_sen' => 1000]);
});

/** A refunded order of the student at the shop, paid at 09:00 today. */
function mkRefundedSale(object $t, array $attrs = []): App\Models\Order
{
    return mkSale($t->shop, '2026-12-03 09:00:00', [[$t->food, 1]], OrderStatus::Refunded, ['refunded_at' => '2026-12-03 02:00:00', 'refund_reason' => 'Food was cold'] + $attrs, $t->student);
}

it('shows the refund, no token and no rating prompt on the student order', function () {
    $order = mkRefundedSale($this);

    $this->getJson("/api/v1/orders/{$order->id}", bearer($this->student))->assertOk()
        ->assertJsonPath('data.status', 'refunded')
        ->assertJsonPath('data.refund', ['at' => '2026-12-03T10:00:00+08:00', 'reason' => 'Food was cold'])
        ->assertJsonPath('data.pickup_token', null)->assertJsonPath('data.can_rate', false);
});

it('keeps an existing rating on a refunded order', function () {
    $order = mkRefundedSale($this);
    FoodRating::factory()->forItem($order->items()->firstOrFail())->create(['stars' => 4]);

    $this->getJson("/api/v1/orders/{$order->id}", bearer($this->student))->assertJsonPath('data.items.0.rating.stars', 4)->assertJsonPath('data.can_rate', false);
});

it('has refund null on orders that were not refunded', function () {
    $order = mkOrder($this->student, OrderStatus::Collected);

    $this->getJson("/api/v1/orders/{$order->id}", bearer($this->student))->assertJsonPath('data.refund', null);
});

it('lists a refunded order in history, never in active, with the refund', function () {
    $order = mkRefundedSale($this);
    $collected = mkOrder($this->student, OrderStatus::Collected, ['collected_at' => now()->subDay()]);

    $this->getJson('/api/v1/orders?scope=active', bearer($this->student))->assertOk()->assertJsonCount(0, 'data');
    $history = $this->getJson('/api/v1/orders?scope=history', bearer($this->student))->assertOk();

    expect(array_column($history->json('data'), 'id'))->toBe([$order->id, $collected->id])
        ->and($history->json('data.0.refund'))->toBe(['at' => '2026-12-03T10:00:00+08:00', 'reason' => 'Food was cold'])
        ->and($history->json('data.1.refund'))->toBeNull();
});

it('puts a refunded order in the stall history with refunded_at, and never in the active queue', function () {
    $order = mkRefundedSale($this);
    $headers = bearer($this->shop->user);

    $this->getJson('/api/v1/partner/orders?scope=active', $headers)->assertOk()->assertJsonCount(0, 'data');
    $this->getJson('/api/v1/partner/orders?scope=history', $headers)->assertOk()->assertJsonCount(1, 'data')
        ->assertJsonPath('data.0.id', $order->id)->assertJsonPath('data.0.status', 'refunded')->assertJsonPath('data.0.refunded_at', '2026-12-03T10:00:00+08:00');
    $this->getJson("/api/v1/partner/orders/{$order->id}", $headers)->assertOk()->assertJsonPath('data.status', 'refunded');
    expect(json_encode($this->getJson('/api/v1/partner/orders?scope=history', $headers)->json()))->not->toContain('pickup_token');
});

it('has refunded_at null on other partner orders', function () {
    $order = mkPartnerOrder($this->shop, OrderStatus::Collected);

    $this->getJson("/api/v1/partner/orders/{$order->id}", bearer($this->shop->user))->assertJsonPath('data.refunded_at', null);
});

it('refuses a handover of a refunded order, by token and by code, exactly like an unknown code', function () {
    $order = mkRefundedSale($this);
    $headers = bearer($this->shop->user);
    $unknown = $this->postJson('/api/v1/partner/handover', ['code' => 'SF-ABCD22'], $headers)->assertNotFound()->getContent();

    foreach ([['code' => $order->code], ['pickup_token' => $order->pickup_token]] as $body) {
        expect($this->postJson('/api/v1/partner/handover', $body, $headers)->assertNotFound()->assertJsonPath('code', 'not_found')->getContent())->toBe($unknown);
    }
    expect($order->fresh()->status)->toBe(OrderStatus::Refunded);
});

it('cannot move a refunded order forward, from the stall or from the model', function (OrderStatus $to) {
    $order = mkRefundedSale($this);

    $this->postJson("/api/v1/partner/orders/{$order->id}/advance", ['status' => $to->value], bearer($this->shop->user))->assertNotFound();

    expect($order->fresh()->status)->toBe(OrderStatus::Refunded)
        ->and(OrderStatus::Refunded->canAdvanceTo($to))->toBeFalse()->and(OrderStatus::Paid->canAdvanceTo(OrderStatus::Refunded))->toBeFalse();
})->with([OrderStatus::Preparing, OrderStatus::Ready, OrderStatus::Collected]);

it('knows which statuses can be refunded', function () {
    $refundable = array_filter(OrderStatus::cases(), fn (OrderStatus $s) => $s->isRefundable());

    expect(array_values($refundable))->toBe([OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready, OrderStatus::Collected]);
});

it('leaves a refunded order out of the dashboard: orders, revenue, items and top foods', function () {
    mkSale($this->shop, '2026-12-03 09:00:00', [[$this->food, 1]]);
    mkRefundedSale($this);
    mkSale($this->shop, '2026-12-03 09:30:00', [[mkFood($this->shop, ['price_sen' => 500, 'name' => 'Refunded Only']), 4]], OrderStatus::Refunded, ['refunded_at' => now()]);

    $data = $this->getJson('/api/v1/partner/dashboard?range=today', bearer($this->shop->user))->assertOk()->json('data');

    expect($data['stats']['orders']['current'])->toBe(1)->and($data['stats']['revenue_sen']['current'])->toBe(1000)->and($data['stats']['items_sold']['current'])->toBe(1)
        ->and(array_column($data['top_foods'], 'name'))->toBe([$this->food->name]);
});

it('leaves a refunded order out of the dashboard CSV export', function () {
    mkRefundedSale($this);

    $csv = $this->get('/api/v1/partner/dashboard/export?range=today', bearer($this->shop->user))->assertOk()->streamedContent();

    expect($csv)->not->toContain($this->food->name);
});

it('keeps the status check strict: no unknown status, refunded allowed', function () {
    $order = mkRefundedSale($this);

    expect(fn () => DB::table('orders')->where('id', $order->id)->update(['status' => 'bogus']))->toThrow(Illuminate\Database\QueryException::class);
});
