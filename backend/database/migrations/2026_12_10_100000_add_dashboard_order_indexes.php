<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** AF-P4: platform-wide range scans by paid_at and refunded_at (the (merchant_id, paid_at) index cannot serve a range over all shops). */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('create index orders_paid_at_index on orders (paid_at) where paid_at is not null');
        Schema::table('orders', fn (Blueprint $table) => $table->index('refunded_at'));
    }

    public function down(): void
    {
        Schema::table('orders', fn (Blueprint $table) => $table->dropIndex(['refunded_at']));
        DB::statement('drop index orders_paid_at_index');
    }
};
