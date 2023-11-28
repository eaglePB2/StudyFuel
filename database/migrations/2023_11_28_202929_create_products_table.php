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
        Schema::create('products', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('partner_ID');
            $table->string('partner_name');
            $table->text('tags');
            $table->text('description');
            $table->integer('quantity');
            $table->decimal('price', 8, 2);
            $table->unsignedBigInteger('offer_ID')->nullable();
            $table->text('capsule_image');
            $table->integer('duration');
            $table->string('status');
            $table->timestamps(); // 'created' and 'modified' timestamps
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('products');
    }
};
