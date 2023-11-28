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
        Schema::create('business_hours', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('partner_id');
            $table->time('start_1');
            $table->time('end_1');
            $table->boolean('is_break')->default(false);
            $table->time('start_2')->nullable();
            $table->time('end_2')->nullable();
            $table->timestamps(); // 'created' and 'modified' timestamps
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('business_hours');
    }
};
