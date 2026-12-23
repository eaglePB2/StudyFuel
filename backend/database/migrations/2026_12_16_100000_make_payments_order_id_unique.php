<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $dupes = DB::table('payments')->select('order_id')->groupBy('order_id')->havingRaw('count(*) > 1')->pluck('order_id');
        if ($dupes->isNotEmpty()) {
            throw new RuntimeException('Orders with more than one payment, fix by hand first: order_id '.$dupes->implode(', '));
        }
        Schema::table('payments', fn (Blueprint $table) => $table->unique('order_id'));
    }

    public function down(): void
    {
        Schema::table('payments', fn (Blueprint $table) => $table->dropUnique(['order_id']));
    }
};
