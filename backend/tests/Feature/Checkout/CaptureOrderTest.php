<?php

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use App\Payments\PaymentGateway;

/** A pending order of 2 x a food with stock 5 (price 850), made through the API. */
function pendingOrder(object $test, ?User $student = null): array
{
    $shop = mkOpenShop();
    $food = mkFood($shop, ['price_sen' => 850, 'stock' => 5]);
    $headers = bearer($student ?? User::factory()->create());
    $id = $test->postJson('/api/v1/orders', cartBody($shop, [[$food, 2]]), $headers)->assertCreated()->json('data.id');

    return [$id, $food, $headers];
}

beforeEach(fn () => freezeAt('10:00:00'));

it('captures an approved payment: paid, ready 30 minutes later, stock down, payment captured', function () {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);
    freezeAt('10:01:10');

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)
        ->assertOk()
        ->assertJsonPath('data.status', 'paid')
        ->assertJsonPath('data.paid_at', '2026-11-30T10:01:10+08:00')
        ->assertJsonPath('data.ready_at', '2026-11-30T10:31:10+08:00');

    $payment = Payment::where('order_id', $id)->firstOrFail();
    expect($food->fresh()->stock)->toBe(3)
        ->and(Order::find($id)->status)->toBe(OrderStatus::Paid)
        ->and($payment->status)->toBe(PaymentStatus::Captured)
        ->and($payment->captured_at)->not->toBeNull();
});

it('is idempotent: a second capture answers 200 and does not charge again', function () {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk();
    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');

    expect(app(PaymentGateway::class)->captureCalls)->toBe(1)->and($food->fresh()->stock)->toBe(3);
});

it('answers 422 payment_declined when not approved and keeps the order retryable', function () {
    [$id, $food, $headers] = pendingOrder($this);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'payment_declined');

    expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment)
        ->and(Payment::where('order_id', $id)->first()->status)->toBe(PaymentStatus::Created)
        ->and($food->fresh()->stock)->toBe(5);

    approveFakePayment($id);
    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');
    expect($food->fresh()->stock)->toBe(3);
});

it('answers 422 out_of_stock, fails the order and never calls the gateway', function (int $stockLeft) {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);
    $food->update(['stock' => $stockLeft]); // sold elsewhere between create and capture

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'out_of_stock');

    expect(app(PaymentGateway::class)->captureCalls)->toBe(0)
        ->and(Order::find($id)->status)->toBe(OrderStatus::Failed) // the status change is committed
        ->and(Payment::where('order_id', $id)->first()->status)->toBe(PaymentStatus::Created)
        ->and($food->fresh()->stock)->toBe($stockLeft);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'order_not_payable');
})->with([0, 1]);

it('captures when stock exactly covers the quantity', function () {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);
    $food->update(['stock' => 2]);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk();

    expect($food->fresh()->stock)->toBe(0);
});

it('answers 422 order_expired past expires_at and saves the order as expired', function () {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);
    freezeAt('10:15:01');

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'order_expired');

    expect(Order::find($id)->status)->toBe(OrderStatus::Expired)
        ->and(app(PaymentGateway::class)->captureCalls)->toBe(0)->and($food->fresh()->stock)->toBe(5);
});

it('can still capture at the expiry instant minus a second', function () {
    [$id, , $headers] = pendingOrder($this);
    approveFakePayment($id);
    freezeAt('10:14:59');

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk();
});

it('answers 422 order_not_payable for cancelled and failed orders', function (OrderStatus $status) {
    $student = User::factory()->create();
    $order = Order::factory()->status($status)->create(['user_id' => $student->id]);

    $this->postJson("/api/v1/orders/{$order->id}/capture", [], bearer($student))
        ->assertUnprocessable()->assertJsonPath('code', 'order_not_payable');
})->with([OrderStatus::Cancelled, OrderStatus::Failed]);

it('answers 502 and changes nothing when the gateway is unreachable, then succeeds on retry', function () {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);
    $real = app(PaymentGateway::class);
    $down = gatewayDown();

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertStatus(502)->assertJsonPath('code', 'payment_gateway_error');

    expect($down->captureCalls)->toBe(1)
        ->and(Order::find($id)->status)->toBe(OrderStatus::PendingPayment)
        ->and(Payment::where('order_id', $id)->first()->status)->toBe(PaymentStatus::Created)
        ->and($food->fresh()->stock)->toBe(5);

    app()->instance(PaymentGateway::class, $real); // the provider is back
    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk();
    expect($food->fresh()->stock)->toBe(3);
});

it('commits the expired status even though the capture is refused', function () {
    [$id, , $headers] = pendingOrder($this);
    freezeAt('10:20:00');

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable();
    $this->getJson("/api/v1/orders/{$id}", $headers)->assertOk()->assertJsonPath('data.status', 'expired');
});

it('answers 502 and releases no food when production has no real driver', function () {
    [$id, $food, $headers] = pendingOrder($this);
    app()->detectEnvironment(fn () => 'production');
    config(['services.payment_driver' => null]);
    app()->forgetInstance(PaymentGateway::class);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)
        ->assertStatus(502)->assertJsonPath('code', 'payment_gateway_error');

    expect($food->fresh()->stock)->toBe(5)->and(Order::find($id)->status)->toBe(OrderStatus::PendingPayment);
});

it('refuses to capture a food hidden or a shop unlisted after the order was created', function (string $change) {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);
    match ($change) {
        'food hidden' => $food->forceFill(['admin_hidden_at' => now()])->save(),
        'food off menu' => $food->update(['is_active' => false]),
        'shop unlisted' => $food->merchant->update(['is_active' => false]),
    };

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'out_of_stock');

    expect(app(PaymentGateway::class)->captureCalls)->toBe(0)
        ->and(Order::find($id)->status)->toBe(OrderStatus::Failed)
        ->and(Payment::where('order_id', $id)->first()->status)->toBe(PaymentStatus::Created)
        ->and($food->fresh()->stock)->toBe(5);
})->with(['food hidden', 'food off menu', 'shop unlisted']);

/** Arms a one-shot failure of the local commit that marks an order paid (the gateway has already charged by then). */
function failNextPaidCommit(): void
{
    $armed = true;
    Order::updating(function (Order $order) use (&$armed) {
        if ($armed && $order->status === OrderStatus::Paid) {
            $armed = false;
            throw new RuntimeException('simulated commit failure');
        }
    });
}

it('finishes paid on retry when the gateway captured but the local commit failed', function (bool $stockGone) {
    [$id, $food, $headers] = pendingOrder($this);
    approveFakePayment($id);
    failNextPaidCommit();

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertStatus(500);

    $payment = Payment::where('order_id', $id)->first();
    expect($payment->status)->toBe(PaymentStatus::Captured)->and($payment->capture_id)->not->toBeNull()
        ->and(Order::find($id)->status)->toBe(OrderStatus::PendingPayment);

    if ($stockGone) {
        $food->update(['stock' => 0, 'admin_hidden_at' => now()]); // sold out and hidden before the retry
    }
    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');

    expect(app(PaymentGateway::class)->captureCalls)->toBe(1) // never charged again
        ->and(Order::find($id)->status)->toBe(OrderStatus::Paid)
        ->and($food->fresh()->stock)->toBe($stockGone ? 0 : 3);
})->with([false, true]);

it('finishes a captured payment even after the order passed its expiry', function () {
    [$id, , $headers] = pendingOrder($this);
    approveFakePayment($id);
    failNextPaidCommit();
    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertStatus(500);

    freezeAt('10:30:00');
    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');
});

/** An order charged by the gateway whose "finish paid" commit failed once: [id, headers, student]. */
function chargedUnfinishedOrder(object $test): array
{
    $student = User::factory()->create();
    [$id, , $headers] = pendingOrder($test, $student);
    approveFakePayment($id);
    failNextPaidCommit();
    $test->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertStatus(500);

    return [$id, $headers];
}

it('never expires or cancels a charged order: the capture retry still finishes it paid', function (string $how) {
    [$id, $headers] = chargedUnfinishedOrder($this);

    match ($how) {
        'poll after expiry' => freezeAt('10:30:00') && $this->getJson("/api/v1/orders/{$id}", $headers)->assertOk()->assertJsonPath('data.status', 'pending_payment'),
        'cancel' => $this->postJson("/api/v1/orders/{$id}/cancel", [], $headers)->assertStatus(422)->assertJsonPath('code', 'order_not_payable'),
        'new order' => $this->postJson('/api/v1/orders', ($shop = mkOpenShop()) && ($food = mkFood($shop, ['stock' => 5])) ? cartBody($shop, [[$food, 1]]) : [], $headers)->assertCreated(),
    };
    expect(Order::find($id)->status)->toBe(OrderStatus::PendingPayment);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');
    expect(Order::find($id)->status)->toBe(OrderStatus::Paid);
})->with(['poll after expiry', 'cancel', 'new order']);

it('still expires an uncaptured past-due order and cancels an uncaptured pending one', function () {
    [$id, , $headers] = pendingOrder($this);
    freezeAt('10:30:00');
    $this->getJson("/api/v1/orders/{$id}", $headers)->assertJsonPath('data.status', 'expired');

    [$id2, , $headers2] = pendingOrder($this);
    $this->postJson("/api/v1/orders/{$id2}/cancel", [], $headers2)->assertOk()->assertJsonPath('data.status', 'cancelled');

    $student = User::factory()->create();
    [$old, , $h] = pendingOrder($this, $student);
    $shop = mkOpenShop();
    $this->postJson('/api/v1/orders', cartBody($shop, [[mkFood($shop, ['stock' => 5]), 1]]), $h)->assertCreated();
    expect(Order::find($old)->status)->toBe(OrderStatus::Cancelled);
});

it('never looks for money to refund on a dead order when the provider captures server-side (PayPal, fake; SF-P4-CHKO-117)', function (string $how) {
    $gateway = app(PaymentGateway::class);
    [$id, , $headers] = pendingOrder($this);
    approveFakePayment($id); // even an approved page: PayPal takes nothing until capture
    $how === 'cancelled' ? $this->postJson("/api/v1/orders/{$id}/cancel", [], $headers)->assertOk() : $this->travel(16)->minutes();

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()
        ->assertJsonPath('code', $how === 'cancelled' ? 'order_not_payable' : 'order_expired');

    $payment = Payment::where('order_id', $id)->firstOrFail();
    expect($gateway->paysBeforeCapture())->toBeFalse()->and($gateway->captureCalls)->toBe(0)->and($gateway->refundCalls)->toBe(0)
        ->and($payment->status)->toBe(PaymentStatus::Created)->and($payment->capture_id)->toBeNull();
})->with(['cancelled', 'expired']);
