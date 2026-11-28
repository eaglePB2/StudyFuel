<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Literal values on purpose: a migration must not change when the enum does.
        // On PostgreSQL this is a varchar with a CHECK constraint.
        Schema::table('users', function (Blueprint $table) {
            $table->enum('role', ['student', 'merchant', 'admin'])->default('student')->after('password');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('role');
        });
    }
};
