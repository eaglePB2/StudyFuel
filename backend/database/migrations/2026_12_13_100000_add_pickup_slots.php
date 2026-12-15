<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** SF-P7 (docs/api/pickup-slots-v1.md): `orders.pickup_at` (null = ASAP) and the stall's places per slot. */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('orders', function (Blueprint $table) {
            $table->timestamp('pickup_at')->nullable();
            $table->index(['merchant_id', 'pickup_at']);
        });
        Schema::table('merchants', fn (Blueprint $table) => $table->unsignedSmallInteger('slot_capacity')->default(10));
        DB::statement('ALTER TABLE merchants ADD CONSTRAINT merchants_slot_capacity_check CHECK (slot_capacity BETWEEN 1 AND 50)');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE merchants DROP CONSTRAINT merchants_slot_capacity_check');
        Schema::table('merchants', fn (Blueprint $table) => $table->dropColumn('slot_capacity'));
        Schema::table('orders', function (Blueprint $table) {
            $table->dropIndex(['merchant_id', 'pickup_at']);
            $table->dropColumn('pickup_at');
        });
    }
};
