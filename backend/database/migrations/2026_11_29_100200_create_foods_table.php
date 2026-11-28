<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('foods', function (Blueprint $table) {
            $table->id();
            $table->foreignId('merchant_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->text('description')->nullable();
            $table->integer('price_sen'); // MYR sen
            $table->integer('stock')->default(0);
            $table->string('image_path')->nullable();
            $table->boolean('is_active')->default(true);
            $table->decimal('rating_average', 3, 2)->default(0); // written in P5
            $table->integer('rating_count')->default(0);
            $table->timestamps();
            $table->index(['merchant_id', 'is_active']);
        });

        DB::statement('ALTER TABLE foods ADD CONSTRAINT foods_price_sen_check CHECK (price_sen >= 0)');
        DB::statement('ALTER TABLE foods ADD CONSTRAINT foods_stock_check CHECK (stock >= 0)');
        DB::statement('ALTER TABLE foods ADD CONSTRAINT foods_rating_count_check CHECK (rating_count >= 0)');
    }

    public function down(): void
    {
        Schema::dropIfExists('foods');
    }
};
