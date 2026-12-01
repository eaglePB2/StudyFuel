<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->string('code', 9)->unique(); // SF-XXXXXX, read out at the stall
            $table->foreignId('user_id')->constrained()->restrictOnDelete();
            $table->foreignId('merchant_id')->constrained()->restrictOnDelete();
            $table->enum('status', ['pending_payment', 'paid', 'failed', 'expired', 'cancelled'])->default('pending_payment');
            $table->integer('total_sen'); // MYR sen
            $table->timestamp('expires_at');
            $table->timestamp('paid_at')->nullable();
            $table->timestamps();
            $table->index(['user_id', 'status']);
        });

        // Name and price are copied at order time; later menu edits never change an old order.
        Schema::create('order_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')->constrained()->cascadeOnDelete();
            $table->foreignId('food_id')->constrained('foods')->restrictOnDelete();
            $table->string('name');
            $table->integer('unit_price_sen');
            $table->integer('quantity');
            $table->integer('line_total_sen');
            $table->unique(['order_id', 'food_id']);
        });

        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')->constrained()->cascadeOnDelete();
            $table->enum('driver', ['paypal', 'fake']);
            $table->string('provider_order_id')->unique(); // makes capture idempotent
            $table->enum('status', ['created', 'captured', 'failed'])->default('created');
            $table->integer('amount_sen');
            $table->timestamp('captured_at')->nullable();
            $table->jsonb('payload')->nullable(); // provider response
            $table->timestamps();
        });

        DB::statement('ALTER TABLE orders ADD CONSTRAINT orders_total_sen_check CHECK (total_sen >= 0)');
        DB::statement('ALTER TABLE order_items ADD CONSTRAINT order_items_quantity_check CHECK (quantity > 0)');
        DB::statement('ALTER TABLE order_items ADD CONSTRAINT order_items_prices_check CHECK (unit_price_sen >= 0 AND line_total_sen >= 0)');
        DB::statement('ALTER TABLE payments ADD CONSTRAINT payments_amount_sen_check CHECK (amount_sen >= 0)');
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
        Schema::dropIfExists('order_items');
        Schema::dropIfExists('orders');
    }
};
