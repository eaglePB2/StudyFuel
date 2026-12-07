<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** docs/admin/af-p2-catalogue.md: why an admin hid a shop, a food or a review. */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('merchants', function (Blueprint $table) {
            $table->string('unlisted_reason', 300)->nullable();
        });
        Schema::table('foods', function (Blueprint $table) {
            $table->timestamp('admin_hidden_at')->nullable();
            $table->string('admin_hidden_reason', 300)->nullable();
        });
        Schema::table('food_ratings', function (Blueprint $table) {
            $table->string('hidden_reason', 300)->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('merchants', fn (Blueprint $table) => $table->dropColumn('unlisted_reason'));
        Schema::table('foods', fn (Blueprint $table) => $table->dropColumn(['admin_hidden_at', 'admin_hidden_reason']));
        Schema::table('food_ratings', fn (Blueprint $table) => $table->dropColumn('hidden_reason'));
    }
};
