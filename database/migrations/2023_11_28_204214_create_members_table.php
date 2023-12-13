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
        Schema::create('members', function (Blueprint $table) {
            $table->id(); // Auto-incrementing primary key
            $table->string('username')->nullable()->comment('Firebase User ID');
            $table->string('phone')->nullable()->comment('Firebase User Phone');
            $table->string('email')->unique()->nullable()->comment('Firebase User Email');
            $table->text("bio")->nullable()->comment('Firebase User bio');
            $table->string('firebase_token')->nullable()->unique()->default(null)->comment('when the user is come from app then we will store the firebase token here');
            $table->softDeletes();// Soft delete column
            $table->timestamps();
            // $table->timestamp('email_verified_at')->nullable();
            // $table->string('password');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('members');
    }
};
