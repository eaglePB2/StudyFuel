<?php

use App\Models\Payment;
use Illuminate\Support\Facades\DB;

it('refuses to add the unique index while an order has two payments', function () {
    $migration = require database_path('migrations/2026_12_16_100000_make_payments_order_id_unique.php');
    $migration->down();
    $payment = Payment::factory()->create();
    Payment::factory()->create(['order_id' => $payment->order_id]);

    expect(fn () => $migration->up())->toThrow(RuntimeException::class, (string) $payment->order_id);
});

it('refuses to drop the failed payment status while a row has it', function () {
    $migration = require database_path('migrations/2026_12_16_100100_remove_failed_payment_status.php');
    $migration->down();
    $payment = Payment::factory()->create();
    DB::table('payments')->where('id', $payment->id)->update(['status' => 'failed']);

    expect(fn () => $migration->up())->toThrow(RuntimeException::class);
});
