<?php

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Support\Facades\DB;

const ORDERS = '/api/v1/orders';

beforeEach(fn () => freezeAt('10:00:00'));

it('creates a pending order with its payment and three urls on the request host', function () {
    $shop = mkOpenShop(['name' => 'Kopi Corner (demo)']);
    $rice = mkFood($shop, ['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 12]);
    $tea = mkFood($shop, ['name' => 'Teh Tarik', 'price_sen' => 250, 'stock' => 5]);
    $student = User::factory()->create();

    $response = $this->postJson('http://10.0.2.2:8000'.ORDERS, cartBody($shop, [[$rice, 2], [$tea, 1]]), bearer($student))
        ->assertCreated();

    $order = Order::firstOrFail();
    expect($order->code)->toMatch('/^SF-[2-9A-HJ-NP-Z]{6}$/');
    $response->assertExactJson([
        'data' => [
            'id' => $order->id, 'code' => $order->code, 'status' => 'pending_payment',
            'merchant' => ['id' => $shop->id, 'name' => 'Kopi Corner (demo)'],
            'items' => [
                ['id' => $response->json('data.items.0.id'), 'food_id' => $rice->id, 'name' => 'Nasi Lemak', 'unit_price_sen' => 850, 'quantity' => 2, 'line_total_sen' => 1700, 'rating' => null],
                ['id' => $response->json('data.items.1.id'), 'food_id' => $tea->id, 'name' => 'Teh Tarik', 'unit_price_sen' => 250, 'quantity' => 1, 'line_total_sen' => 250, 'rating' => null],
            ],
            'total_sen' => 1950,
            'created_at' => '2026-11-30T10:00:00+08:00',
            'expires_at' => '2026-11-30T10:15:00+08:00',
            'paid_at' => null, 'pickup_at' => null, 'ready_at' => null, 'pickup_token' => null,
            'status_times' => ['paid' => null, 'preparing' => null, 'ready' => null, 'collected' => null],
            'can_rate' => false, 'refund' => null,
        ],
        'payment' => [
            'approve_url' => $response->json('payment.approve_url'),
            'return_url' => "http://10.0.2.2:8000/payments/return?order={$order->id}",
            'cancel_url' => "http://10.0.2.2:8000/payments/cancel?order={$order->id}",
        ],
    ]);
    expect($response->json('payment.approve_url'))->toStartWith('http://10.0.2.2:8000/dev/fake-paypal/DEMO-');

    $payment = Payment::firstOrFail();
    expect($order->user_id)->toBe($student->id)->and($order->merchant_id)->toBe($shop->id)
        ->and($payment->order_id)->toBe($order->id)->and($payment->driver)->toBe('fake')
        ->and($payment->status)->toBe(PaymentStatus::Created)->and($payment->amount_sen)->toBe(1950)
        ->and($response->json('payment.approve_url'))->toEndWith($payment->provider_order_id);
    expect(OrderItem::count())->toBe(2);
});

it('does not touch stock at creation', function () {
    $shop = mkOpenShop();
    $food = mkFood($shop, ['stock' => 5]);

    $this->postJson(ORDERS, cartBody($shop, [[$food, 2]]), browseHeaders())->assertCreated();

    expect($food->fresh()->stock)->toBe(5);
});

it('copies name and price so later menu edits do not change the order', function () {
    $shop = mkOpenShop();
    $food = mkFood($shop, ['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 12]);
    $headers = browseHeaders();
    $id = $this->postJson(ORDERS, cartBody($shop, [[$food, 2]]), $headers)->assertCreated()->json('data.id');

    $food->update(['name' => 'Renamed', 'price_sen' => 9999]);

    $this->getJson("/api/v1/orders/{$id}", $headers)->assertOk()
        ->assertJsonPath('data.items.0.name', 'Nasi Lemak')
        ->assertJsonPath('data.items.0.unit_price_sen', 850)
        ->assertJsonPath('data.total_sen', 1700);
});

it('cancels the student\'s other pending orders but not anyone else\'s', function () {
    $shop = mkOpenShop();
    $food = mkFood($shop);
    $student = User::factory()->create();
    $headers = bearer($student);
    $other = Order::factory()->create(['user_id' => $student->id]);
    $paid = Order::factory()->paid()->create(['user_id' => $student->id]);
    $strangers = Order::factory()->create();

    $first = $this->postJson(ORDERS, cartBody($shop, [[$food, 1]]), $headers)->assertCreated()->json('data.id');
    expect($other->fresh()->status)->toBe(OrderStatus::Cancelled);

    $this->postJson(ORDERS, cartBody($shop, [[$food, 1]]), $headers)->assertCreated();

    expect(Order::find($first)->status)->toBe(OrderStatus::Cancelled)
        ->and($paid->fresh()->status)->toBe(OrderStatus::Paid)
        ->and($strangers->fresh()->status)->toBe(OrderStatus::PendingPayment)
        ->and(Order::where('user_id', $student->id)->where('status', OrderStatus::PendingPayment)->count())->toBe(1);
});

it('saves an overdue pending order as expired, not cancelled', function () {
    $shop = mkOpenShop();
    $student = User::factory()->create();
    $overdue = Order::factory()->create(['user_id' => $student->id, 'expires_at' => now()->subMinute()]);

    $this->postJson(ORDERS, cartBody($shop, [[mkFood($shop), 1]]), bearer($student))->assertCreated();

    expect($overdue->fresh()->status)->toBe(OrderStatus::Expired);
});

it('answers 422 cart_invalid with the quote and creates nothing', function (Closure $break) {
    $shop = mkOpenShop();
    $food = mkFood($shop, ['stock' => 1]);
    $student = User::factory()->create();
    $pending = Order::factory()->create(['user_id' => $student->id]);
    $break($shop, $food);

    $response = $this->postJson(ORDERS, cartBody($shop, [[$food, 2]]), bearer($student))
        ->assertUnprocessable()
        ->assertJsonPath('code', 'cart_invalid')
        ->assertJsonPath('quote.can_order', false)
        ->assertJsonStructure(['message', 'code', 'quote' => ['merchant', 'lines', 'total_sen', 'blocking', 'can_order', 'prep_minutes']]);

    expect($response->json('quote.lines.0.food_id'))->toBe($food->id)
        ->and(Order::count())->toBe(1)->and(Payment::count())->toBe(0)
        ->and($pending->fresh()->status)->toBe(OrderStatus::PendingPayment); // untouched
})->with([
    'insufficient stock' => function () {},
    'sold out' => fn ($shop, $food) => $food->update(['stock' => 0]),
    'inactive food' => fn ($shop, $food) => $food->update(['is_active' => false, 'stock' => 5]),
    'merchant closed' => function ($shop, $food) {
        $food->update(['stock' => 5]);
        $shop->hours()->delete();
    },
    'merchant inactive' => function ($shop, $food) {
        $food->update(['stock' => 5]);
        $shop->update(['is_active' => false]);
    },
]);

it('answers 404 for an unknown merchant and 422 for a malformed body', function () {
    $this->postJson(ORDERS, ['merchant_id' => 999999, 'items' => [['food_id' => 1, 'quantity' => 1]]], browseHeaders())
        ->assertNotFound();
    $this->postJson(ORDERS, ['merchant_id' => 1, 'items' => []], browseHeaders())
        ->assertUnprocessable()->assertJsonValidationErrors('items');
});

it('answers 502 payment_gateway_error and saves nothing when the gateway is down', function () {
    $shop = mkOpenShop();
    $food = mkFood($shop);
    $student = User::factory()->create();
    $pending = Order::factory()->create(['user_id' => $student->id]);
    gatewayDown();

    $this->postJson(ORDERS, cartBody($shop, [[$food, 1]]), bearer($student))
        ->assertStatus(502)->assertExactJson(['message' => 'The payment service is unavailable. Try again.', 'code' => 'payment_gateway_error']);

    expect(Order::count())->toBe(1)->and(OrderItem::count())->toBe(0)->and(Payment::count())->toBe(0)
        ->and($pending->fresh()->status)->toBe(OrderStatus::PendingPayment);
});

it('throttles to 10 creates a minute per student', function () {
    $shop = mkOpenShop(); // an unknown food makes every call a cheap cart_invalid 422; they still count
    $headers = bearer(User::factory()->create());
    $body = ['merchant_id' => $shop->id, 'items' => [['food_id' => 999999, 'quantity' => 1]]];

    foreach (range(1, 10) as $i) {
        $this->postJson(ORDERS, $body, $headers)->assertUnprocessable();
    }
    $this->postJson(ORDERS, $body, $headers)->assertStatus(429)->assertJsonPath('code', 'throttled');

    $this->postJson(ORDERS, $body, browseHeaders())->assertUnprocessable(); // another student has their own budget
});

it('locks the student row inside the transaction, so one student creates orders one at a time', function () {
    $shop = mkOpenShop();
    $food = mkFood($shop, ['stock' => 5]);
    $student = User::factory()->create();
    $headers = bearer($student);
    $locked = [];
    $base = DB::transactionLevel(); // the test itself may already sit in a transaction
    DB::listen(function ($q) use (&$locked, $student) {
        $isUserLock = preg_match('/from "users" .*for update/i', $q->sql) && in_array($student->id, $q->bindings, true);
        $isUserLock && $locked[] = DB::transactionLevel();
    });

    $this->postJson(ORDERS, cartBody($shop, [[$food, 1]]), $headers)->assertCreated();

    expect($locked)->not->toBeEmpty()->each->toBeGreaterThan($base);
});
