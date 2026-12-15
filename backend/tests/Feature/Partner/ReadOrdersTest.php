<?php

use App\Enums\OrderStatus;
use Illuminate\Support\Facades\DB;

const PARTNER_NEVER_PAID = [OrderStatus::PendingPayment, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Failed];

beforeEach(function () {
    freezeAt('10:00:00');
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
});

it('shows exactly the contract fields and never the pickup token', function () {
    $order = mkPartnerOrder($this->shop, OrderStatus::Preparing);
    $order->user->update(['name' => 'Aina binti Rahman']);
    $order->items()->update(['name' => 'Nasi Lemak', 'quantity' => 2]);
    $order->items()->create(['food_id' => mkFood($this->shop)->id, 'name' => 'Teh Tarik', 'unit_price_sen' => 300, 'quantity' => 1, 'line_total_sen' => 300]);

    $response = $this->getJson("/api/v1/partner/orders/{$order->id}", $this->headers)->assertOk()->assertExactJson(['data' => [
        'id' => $order->id, 'code' => $order->code, 'status' => 'preparing', 'customer' => 'Aina R.',
        'items' => [['name' => 'Nasi Lemak', 'quantity' => 2], ['name' => 'Teh Tarik', 'quantity' => 1]],
        'item_count' => 3, 'total_sen' => $order->total_sen,
        'paid_at' => '2026-11-30T10:00:00+08:00', 'pickup_at' => null, 'refunded_at' => null,
        'ready_at' => now()->addMinutes(config('studyfuel.prep_minutes'))->setTimezone('Asia/Kuala_Lumpur')->toIso8601String(),
        'status_times' => ['paid' => '2026-11-30T10:00:00+08:00', 'preparing' => '2026-11-30T10:00:00+08:00', 'ready' => null, 'collected' => null],
    ]]);

    expect($response->getContent())->not->toContain($order->pickup_token)->not->toContain('pickup_token');
});

it('names the customer without email or phone', function (string $name, string $expected) {
    $order = mkPartnerOrder($this->shop);
    $order->user->update(['name' => $name]);

    $response = $this->getJson("/api/v1/partner/orders/{$order->id}", $this->headers)->assertOk()->assertJsonPath('data.customer', $expected);

    expect($response->getContent())->not->toContain($order->user->email)->not->toContain((string) $order->user->phone);
})->with([['Aina binti Rahman', 'Aina R.'], ['Aina', 'Aina']]);

it('404s other shops, unknown ids and never-paid orders on show', function () {
    $other = mkPartnerOrder(mkShop());
    $this->getJson("/api/v1/partner/orders/{$other->id}", $this->headers)->assertNotFound()->assertJsonPath('code', 'not_found');
    $this->getJson('/api/v1/partner/orders/999999', $this->headers)->assertNotFound();

    foreach (PARTNER_NEVER_PAID as $status) {
        $this->getJson('/api/v1/partner/orders/'.mkPartnerOrder($this->shop, $status)->id, $this->headers)->assertNotFound();
    }
});

it('lists active orders oldest paid first with id as tie-break, only this shop and only paid ones', function () {
    $second = mkPartnerOrder($this->shop, OrderStatus::Ready, ['paid_at' => now()->subMinutes(5)]);
    $first = mkPartnerOrder($this->shop, OrderStatus::Paid, ['paid_at' => now()->subMinutes(10)]);
    $tieA = mkPartnerOrder($this->shop, OrderStatus::Preparing, ['paid_at' => now()]);
    $tieB = mkPartnerOrder($this->shop, OrderStatus::Paid, ['paid_at' => now()]);
    mkPartnerOrder($this->shop, OrderStatus::Collected);
    mkPartnerOrder(mkShop());
    foreach (PARTNER_NEVER_PAID as $status) {
        mkPartnerOrder($this->shop, $status);
    }

    $this->getJson('/api/v1/partner/orders?scope=active', $this->headers)->assertOk()
        ->assertJsonPath('data.*.id', [$first->id, $second->id, $tieA->id, $tieB->id])
        ->assertJsonStructure(['data', 'meta' => ['current_page', 'last_page', 'per_page', 'total'], 'links']);
});

it('lists history latest handover first with id as tie-break, and never the other scopes', function () {
    $old = mkPartnerOrder($this->shop, OrderStatus::Collected, ['collected_at' => now()->subHour()]);
    $tieA = mkPartnerOrder($this->shop, OrderStatus::Collected, ['collected_at' => now()]);
    $tieB = mkPartnerOrder($this->shop, OrderStatus::Collected, ['collected_at' => now()]);
    mkPartnerOrder($this->shop, OrderStatus::Ready);
    mkPartnerOrder(mkShop(), OrderStatus::Collected);
    foreach (PARTNER_NEVER_PAID as $status) {
        mkPartnerOrder($this->shop, $status);
    }

    $this->getJson('/api/v1/partner/orders?scope=history', $this->headers)->assertOk()
        ->assertJsonPath('data.*.id', [$tieB->id, $tieA->id, $old->id]);
});

it('pages 20 at a time', function () {
    foreach (range(1, 21) as $i) {
        mkPartnerOrder($this->shop);
    }

    $this->getJson('/api/v1/partner/orders?scope=active', $this->headers)->assertOk()
        ->assertJsonCount(20, 'data')->assertJsonPath('meta.total', 21)->assertJsonPath('meta.per_page', 20);
    $this->getJson('/api/v1/partner/orders?scope=active&page=2', $this->headers)->assertOk()
        ->assertJsonCount(1, 'data')->assertJsonPath('meta.current_page', 2);
});

it('needs a valid scope', function (?string $scope) {
    $this->getJson('/api/v1/partner/orders'.($scope === null ? '' : "?scope={$scope}"), $this->headers)
        ->assertUnprocessable()->assertJsonValidationErrors('scope');
})->with([null, 'bogus', 'collected']);

it('never puts a pickup token in the list', function () {
    $order = mkPartnerOrder($this->shop, OrderStatus::Collected);
    $active = mkPartnerOrder($this->shop);

    foreach (['active' => $active, 'history' => $order] as $scope => $o) {
        $body = $this->getJson("/api/v1/partner/orders?scope={$scope}", $this->headers)->assertOk()->getContent();
        expect($body)->not->toContain($o->pickup_token)->not->toContain('pickup_token');
    }
});

it('does not run a query per order', function () {
    foreach (range(1, 5) as $i) {
        mkPartnerOrder($this->shop);
    }
    DB::enableQueryLog();
    $this->getJson('/api/v1/partner/orders?scope=active', $this->headers)->assertOk();

    // token lookup, user, merchant, count, page, users, items: independent of the number of orders
    expect(count(DB::getQueryLog()))->toBeLessThan(10);
});
