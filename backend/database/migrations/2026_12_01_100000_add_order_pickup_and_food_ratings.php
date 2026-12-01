<?php

use App\Models\Order;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const OLD_STATUSES = ['pending_payment', 'paid', 'failed', 'expired', 'cancelled'];

    private const NEW_STATUSES = [...self::OLD_STATUSES, 'preparing', 'ready', 'collected'];

    public function up(): void
    {
        Schema::table('orders', function (Blueprint $table) {
            $table->string('pickup_token', 43)->nullable()->unique();
            $table->timestamp('preparing_at')->nullable();
            $table->timestamp('marked_ready_at')->nullable();
            $table->timestamp('collected_at')->nullable();
        });
        $this->replaceStatusCheck(self::NEW_STATUSES);

        // Orders paid before this migration get a token too, so the rule below holds for every row.
        // chunkById pages by id, not offset: each() would skip rows as the updated ones leave the whereNull set.
        DB::table('orders')->where('status', 'paid')->whereNull('pickup_token')->chunkById(500, function ($orders) {
            foreach ($orders as $o) {
                DB::table('orders')->where('id', $o->id)->update(['pickup_token' => Order::newPickupToken()]);
            }
        });
        DB::statement("ALTER TABLE orders ADD CONSTRAINT orders_pickup_token_check CHECK (status NOT IN ('paid','preparing','ready','collected') OR pickup_token IS NOT NULL)");

        Schema::create('food_ratings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_item_id')->unique()->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->restrictOnDelete();
            $table->foreignId('food_id')->constrained('foods')->restrictOnDelete();
            $table->smallInteger('stars');
            $table->text('comment')->nullable();
            $table->timestamp('hidden_at')->nullable(); // set by admins (AF); hidden ratings leave averages and reviews
            $table->timestamps();
            $table->index(['food_id', 'hidden_at', 'updated_at']);
        });
        DB::statement('ALTER TABLE food_ratings ADD CONSTRAINT food_ratings_stars_check CHECK (stars BETWEEN 1 AND 5)');
        DB::statement('ALTER TABLE food_ratings ADD CONSTRAINT food_ratings_comment_check CHECK (char_length(comment) <= 500)');
    }

    public function down(): void
    {
        Schema::dropIfExists('food_ratings');
        DB::statement('ALTER TABLE orders DROP CONSTRAINT orders_pickup_token_check');
        DB::table('orders')->whereIn('status', ['preparing', 'ready', 'collected'])->update(['status' => 'paid']);
        $this->replaceStatusCheck(self::OLD_STATUSES);
        Schema::table('orders', function (Blueprint $table) {
            $table->dropColumn(['pickup_token', 'preparing_at', 'marked_ready_at', 'collected_at']);
        });
    }

    /** `enum` columns are varchar + CHECK on PostgreSQL; the CHECK has to be rebuilt to change the values. */
    private function replaceStatusCheck(array $statuses): void
    {
        $list = "'".implode("','", $statuses)."'";
        DB::statement('ALTER TABLE orders DROP CONSTRAINT orders_status_check');
        DB::statement("ALTER TABLE orders ADD CONSTRAINT orders_status_check CHECK (status IN ({$list}))");
    }
};
