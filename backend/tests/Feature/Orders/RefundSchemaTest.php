<?php

use App\Console\Dev\DemoRefundedOrder;
use App\Enums\OrderStatus;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use Database\Seeders\BrowseDemoSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;

it('accepts the refunded status on orders and payments, still refuses unknown ones', function () {
    $order = Order::factory()->status(OrderStatus::Refunded)->create();
    $payment = Payment::factory()->create(['order_id' => $order->id, 'status' => 'refunded']);

    expect($order->fresh()->status)->toBe(OrderStatus::Refunded)->and($payment->fresh()->status->value)->toBe('refunded');
    expect(fn () => DB::table('orders')->where('id', $order->id)->update(['status' => 'bogus']))->toThrow(QueryException::class);
    expect(fn () => DB::table('payments')->where('id', $payment->id)->update(['status' => 'bogus']))->toThrow(QueryException::class);
});

it('still demands a pickup token for paid-to-collected orders but lets a refunded one keep it', function () {
    $refunded = Order::factory()->status(OrderStatus::Refunded)->create();

    expect($refunded->pickup_token)->not->toBeNull();
    expect(fn () => DB::table('orders')->where('id', $refunded->id)->update(['status' => 'paid', 'pickup_token' => null]))->toThrow(QueryException::class);
});

it('backfills capture_id from the stored PayPal response, and a fake id for fake payments', function () {
    $migration = require database_path('migrations/2026_12_09_100000_add_order_refunds.php');
    $migration->down(); // back to the old shape, then insert the old rows and run the real up()
    $insert = fn (string $driver, string $status, ?array $payload) => DB::table('payments')->insertGetId([
        'order_id' => Order::factory()->create()->id, 'driver' => $driver, 'provider_order_id' => 'P-'.uniqid(), 'status' => $status, 'amount_sen' => 100,
        'payload' => $payload === null ? null : json_encode($payload), 'created_at' => now(), 'updated_at' => now(),
    ]);
    $paypal = $insert('paypal', 'captured', ['purchase_units' => [['payments' => ['captures' => [['id' => 'CAP-ABC']]]]]]);
    $fake = $insert('fake', 'captured', ['approved' => true]);
    $unpaid = $insert('paypal', 'created', ['purchase_units' => [['payments' => ['captures' => [['id' => 'CAP-NO']]]]]]);
    $odd = $insert('paypal', 'captured', ['unexpected' => true]);

    $migration->up();

    expect(Payment::find($paypal)->capture_id)->toBe('CAP-ABC')->and(Payment::find($fake)->capture_id)->toBe("FAKE-CAP-{$fake}")
        ->and(Payment::find($unpaid)->capture_id)->toBeNull()->and(Payment::find($odd)->capture_id)->toBeNull();
});

it('creates the demo refunded order idempotently, and a refundable or failing one on request', function () {
    $this->artisan('studyfuel:demo-refunded-order')->assertFailed();

    $this->seed(BrowseDemoSeeder::class);
    User::factory()->create(['email' => 'student@studyfuel.test']);

    $this->artisan('studyfuel:demo-refunded-order')->assertSuccessful();
    $this->artisan('studyfuel:demo-refunded-order')->assertSuccessful();
    $order = Order::where('code', DemoRefundedOrder::CODE)->sole();
    expect($order->status)->toBe(OrderStatus::Refunded)->and($order->refund_reason)->toBe(DemoRefundedOrder::REASON)->and($order->payment->refund_id)->not->toBeNull();

    $this->artisan('studyfuel:demo-refunded-order --refundable')->assertSuccessful();
    $this->artisan('studyfuel:demo-refunded-order --refundable --fail')->assertSuccessful();
    $paid = Order::where('status', OrderStatus::Paid)->get();
    expect($paid)->toHaveCount(2)->and($paid->pluck('code')->filter(fn ($c) => str_starts_with($c, 'SF-FAIL')))->toHaveCount(1)
        ->and($paid->every(fn (Order $o) => $o->payment->capture_id !== null))->toBeTrue();

    $this->artisan('studyfuel:demo-refunded-order --refundable --no-capture')->assertSuccessful();
    $bare = Order::where('status', OrderStatus::Paid)->get()->filter(fn (Order $o) => $o->payment->capture_id === null);
    expect($bare)->toHaveCount(1);
});
