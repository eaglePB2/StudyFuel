<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('member_id');
            $table->integer('quantity');
            $table->decimal('total_price', 8, 2);
            $table->unsignedBigInteger('method_id');
            $table->boolean('status')->default(false);//processing and completed
            $table->string('payment_id')->nullable();
            $table->timestamps(); // 'created' and 'modified' timestamps
            $table->softDeletes();// Soft delete column
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};
