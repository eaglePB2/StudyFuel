<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const ORDER_STATUSES = ['pending_payment', 'paid', 'failed', 'expired', 'cancelled', 'preparing', 'ready', 'collected'];

    private const PAYMENT_STATUSES = ['created', 'captured', 'failed'];

    public function up(): void
    {
        Schema::table('orders', function (Blueprint $table) {
            $table->timestamp('refunded_at')->nullable();
            $table->string('refund_reason', 300)->nullable();
        });
        // orders_pickup_token_check needs no change: it only demands a token for paid..collected, so a refunded order may keep its token.
        $this->replaceCheck('orders', [...self::ORDER_STATUSES, 'refunded']);

        Schema::table('payments', function (Blueprint $table) {
            $table->string('capture_id')->nullable()->index();
            $table->string('refund_id')->nullable();
            $table->timestamp('refunded_at')->nullable();
            $table->string('refund_status')->nullable(); // the provider's word: COMPLETED or PENDING
        });
        $this->replaceCheck('payments', [...self::PAYMENT_STATUSES, 'refunded']);

        // Existing captured payments: PayPal's capture id sits in the stored response; fake payments get a fake one.
        DB::statement("UPDATE payments SET capture_id = payload->'purchase_units'->0->'payments'->'captures'->0->>'id' WHERE status = 'captured' AND driver = 'paypal' AND capture_id IS NULL");
        DB::statement("UPDATE payments SET capture_id = 'FAKE-CAP-' || id WHERE status = 'captured' AND driver = 'fake' AND capture_id IS NULL");
    }

    public function down(): void
    {
        // shortcut: refunds are not reversible; a refunded order falls back to collected so the old checks hold.
        DB::table('orders')->where('status', 'refunded')->update(['status' => 'collected']);
        DB::table('payments')->where('status', 'refunded')->update(['status' => 'captured']);
        $this->replaceCheck('orders', self::ORDER_STATUSES);
        $this->replaceCheck('payments', self::PAYMENT_STATUSES);
        Schema::table('payments', fn (Blueprint $table) => $table->dropColumn(['capture_id', 'refund_id', 'refunded_at', 'refund_status']));
        Schema::table('orders', fn (Blueprint $table) => $table->dropColumn(['refunded_at', 'refund_reason']));
    }

    /** `enum` columns are varchar + CHECK on PostgreSQL; the CHECK has to be rebuilt to change the values. */
    private function replaceCheck(string $table, array $statuses): void
    {
        $list = "'".implode("','", $statuses)."'";
        DB::statement("ALTER TABLE {$table} DROP CONSTRAINT {$table}_status_check");
        DB::statement("ALTER TABLE {$table} ADD CONSTRAINT {$table}_status_check CHECK (status IN ({$list}))");
    }
};
