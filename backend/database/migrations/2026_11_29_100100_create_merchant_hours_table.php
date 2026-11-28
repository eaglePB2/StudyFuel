<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // One row per OPEN day; no row = closed that day.
        Schema::create('merchant_hours', function (Blueprint $table) {
            $table->id();
            $table->foreignId('merchant_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('weekday'); // 1 = Monday ... 7 = Sunday
            $table->time('opens_at');
            $table->time('closes_at');
            $table->time('break_starts_at')->nullable();
            $table->time('break_ends_at')->nullable();
            $table->unique(['merchant_id', 'weekday']);
        });

        DB::statement('ALTER TABLE merchant_hours ADD CONSTRAINT merchant_hours_weekday_check CHECK (weekday BETWEEN 1 AND 7)');
    }

    public function down(): void
    {
        Schema::dropIfExists('merchant_hours');
    }
};
