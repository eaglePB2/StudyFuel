<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // Nothing writes `failed` (a failed order leaves its payment `created`); a row that has it needs a human decision.
        if (DB::table('payments')->where('status', 'failed')->exists()) {
            throw new RuntimeException("Payments with status 'failed' exist; decide what they become before removing the status.");
        }
        $this->replaceCheck(['created', 'captured', 'refunded']);
    }

    public function down(): void
    {
        $this->replaceCheck(['created', 'captured', 'failed', 'refunded']);
    }

    /** `enum` columns are varchar + CHECK on PostgreSQL; the CHECK has to be rebuilt to change the values. */
    private function replaceCheck(array $statuses): void
    {
        $list = "'".implode("','", $statuses)."'";
        DB::statement('ALTER TABLE payments DROP CONSTRAINT payments_status_check');
        DB::statement("ALTER TABLE payments ADD CONSTRAINT payments_status_check CHECK (status IN ({$list}))");
    }
};
