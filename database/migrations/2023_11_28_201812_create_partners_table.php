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
        Schema::create('partners', function (Blueprint $table) {
            $table->id();
            $table->string('firebase_token')->nullable()->unique()->default(null)->comment('when the user is come from app then we will store the firebase token here');
            $table->string('email')->unique();
            $table->string('password');
            $table->string('partner_name');
            $table->text('tags');
            $table->string('business_name');
            $table->string('location');
            $table->decimal('rating', 3, 2);
            $table->timestamps(); // 'created' and 'modified' timestamps
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('partners');
    }
};
