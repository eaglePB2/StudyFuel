<?php

use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Payment;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

it('keeps order codes unique', function () {
    $order = Order::factory()->create();

    Order::factory()->create(['code' => $order->code]);
})->throws(QueryException::class);

it('keeps provider order ids unique', function () {
    $payment = Payment::factory()->create();

    Payment::factory()->create(['provider_order_id' => $payment->provider_order_id]);
})->throws(QueryException::class);

it('refuses a second payment for one order', function () {
    $payment = Payment::factory()->create();

    Payment::factory()->create(['order_id' => $payment->order_id]);
})->throws(QueryException::class);

it('rejects an unknown status', function () {
    $order = Order::factory()->create();

    DB::table('orders')->where('id', $order->id)->update(['status' => 'shipped']);
})->throws(QueryException::class);

it('rejects an unknown payment status or driver', function (string $column, string $value) {
    $payment = Payment::factory()->create();

    DB::table('payments')->where('id', $payment->id)->update([$column => $value]);
})->throws(QueryException::class)->with([['status', 'bogus'], ['status', 'failed'], ['driver', 'braintree']]);

it('rejects negative totals and a zero quantity', function (Closure $insert) {
    $insert();
})->throws(QueryException::class)->with([
    'negative total' => fn () => Order::factory()->create(['total_sen' => -1]),
    'zero quantity' => fn () => OrderItem::factory()->create(['quantity' => 0]),
]);

it('allows a food once per order', function () {
    $item = OrderItem::factory()->create();

    OrderItem::factory()->create(['order_id' => $item->order_id, 'food_id' => $item->food_id]);
})->throws(QueryException::class);

it('refuses to delete a user, merchant or food that has orders', function (string $table) {
    $item = OrderItem::factory()->create();
    $order = $item->order;
    $ids = ['users' => $order->user_id, 'merchants' => $order->merchant_id, 'foods' => $item->food_id];

    DB::table($table)->where('id', $ids[$table])->delete();
})->throws(QueryException::class)->with(['users', 'merchants', 'foods']);

it('deletes items and payments with their order', function () {
    $item = OrderItem::factory()->create();
    $payment = Payment::factory()->create(['order_id' => $item->order_id]);

    $item->order->delete();

    expect(OrderItem::count())->toBe(0)->and(Payment::count())->toBe(0);
});

it('creates the three tables with the contract columns', function () {
    expect(Schema::getColumnListing('orders'))->toContain('code', 'user_id', 'merchant_id', 'status', 'total_sen', 'expires_at', 'paid_at')
        ->and(Schema::getColumnListing('order_items'))->toContain('order_id', 'food_id', 'name', 'unit_price_sen', 'quantity', 'line_total_sen')
        ->and(Schema::getColumnListing('payments'))->toContain('order_id', 'driver', 'provider_order_id', 'status', 'amount_sen', 'captured_at', 'payload');
});
