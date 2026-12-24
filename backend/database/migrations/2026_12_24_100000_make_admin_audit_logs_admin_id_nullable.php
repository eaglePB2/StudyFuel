<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** Automatic actions (a late-payment refund) have no admin: admin_id null reads as "System". */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('admin_audit_logs', function (Blueprint $table) {
            $table->foreignId('admin_id')->nullable()->change();
        });
    }

    public function down(): void
    {
        // The audit log is append-only: never delete System rows to make the column NOT NULL again.
        if (DB::table('admin_audit_logs')->whereNull('admin_id')->exists()) {
            throw new RuntimeException('Cannot roll back: admin_audit_logs has System entries (admin_id null). The audit log is append-only, so they are not deleted.');
        }

        Schema::table('admin_audit_logs', function (Blueprint $table) {
            $table->foreignId('admin_id')->nullable(false)->change();
        });
    }
};
