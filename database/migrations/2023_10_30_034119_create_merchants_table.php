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
        Schema::create('merchants', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('header_image', 60)->nullable();
            $table->json('tags');
            $table->unsignedBigInteger('owner_id');
            $table->unsignedBigInteger('business_hour_id');
            $table->unsignedBigInteger('location_id');
            $table->unsignedBigInteger('rating_id');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('merchants');
    }
};
