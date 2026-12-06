<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('admin_audit_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('admin_id')->constrained('users')->restrictOnDelete();
            $table->string('action')->index();
            $table->nullableMorphs('subject');
            $table->jsonb('changes')->nullable(); // {field: [old, new]}
            $table->string('ip', 45)->nullable();
            $table->timestampTz('created_at')->index(); // no updated_at: rows are never edited
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('admin_audit_logs');
    }
};
