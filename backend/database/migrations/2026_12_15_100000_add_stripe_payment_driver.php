<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        $this->replaceCheck(['paypal', 'fake', 'stripe']);
    }

    public function down(): void
    {
        // shortcut: stripe payments cannot exist under the old CHECK; rolling back with any present fails loudly.
        $this->replaceCheck(['paypal', 'fake']);
    }

    /** `enum` columns are varchar + CHECK on PostgreSQL; the CHECK has to be rebuilt to change the values. */
    private function replaceCheck(array $drivers): void
    {
        $list = "'".implode("','", $drivers)."'";
        DB::statement('ALTER TABLE payments DROP CONSTRAINT payments_driver_check');
        DB::statement("ALTER TABLE payments ADD CONSTRAINT payments_driver_check CHECK (driver IN ({$list}))");
    }
};
