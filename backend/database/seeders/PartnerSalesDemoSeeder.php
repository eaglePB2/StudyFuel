<?php

namespace Database\Seeders;

use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\User;
use App\Support\OrderCode;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Random\Engine\Mt19937;
use Random\Randomizer;
use RuntimeException;

/**
 * Dev-only (docs/api/partner-dashboard-v1.md): about 35 days of collected orders at "Kopi Corner (demo)" so the Sales tab has
 * something to show. Run by hand, never from DatabaseSeeder; needs BrowseDemoSeeder first. Idempotent: it removes the demo
 * shopper's ratings and orders, then rebuilds them from a fixed random seed (its own Randomizer). No payments, no stock changes.
 */
class PartnerSalesDemoSeeder extends Seeder
{
    private const EMAIL = 'sales-demo-student@studyfuel.test';

    private const DAYS = 35;

    /** Own generator: the global mt_rand state is never touched, so nothing else in the process can shift the sequence. */
    private Randomizer $rng;

    /** Local hours, busy ones repeated so they are picked more often. */
    private const HOURS = [8, 8, 8, 9, 9, 9, 10, 11, 12, 12, 12, 13, 13, 13, 14, 14, 15, 16];

    private const COMMENTS = ['Demo review: tasty and quick.', 'Demo review: lovely, will order again.', 'Demo review: a bit cold.', 'Demo review: great value.'];

    public function run(): void
    {
        if (! app()->environment(['local', 'testing'])) {
            throw new RuntimeException('PartnerSalesDemoSeeder only runs when APP_ENV is local or testing.');
        }

        $shop = Merchant::query()->where('name', 'Kopi Corner (demo)')->first()
            ?? throw new RuntimeException('Run BrowseDemoSeeder first: "Kopi Corner (demo)" does not exist.');
        $foods = $shop->foods()->where('is_active', true)->orderBy('id')->get();
        $student = $this->student();

        DB::transaction(function () use ($shop, $foods, $student) {
            FoodRating::query()->where('user_id', $student->id)->delete();
            Order::query()->where('user_id', $student->id)->delete(); // lines cascade

            $this->rng = new Randomizer(new Mt19937(20261203));
            $now = CarbonImmutable::now(config('studyfuel.timezone'));
            $items = [];
            for ($d = self::DAYS - 1; $d >= 0; $d--) {
                for ($n = $this->rng->getInt(6, 16); $n > 0; $n--) {
                    $paidAt = $now->startOfDay()->subDays($d)->setTime(self::HOURS[$this->rng->getInt(0, count(self::HOURS) - 1)], $this->rng->getInt(0, 59), $this->rng->getInt(0, 59))->utc(); // stored as given, so UTC
                    if ($paidAt->greaterThan($now)) {
                        continue;
                    }
                    array_push($items, ...$this->order($shop, $student, $foods, $paidAt));
                }
            }
            $this->rate($items, $student);
        });
    }

    private function student(): User
    {
        $student = User::firstOrNew(['email' => self::EMAIL]);
        if (! $student->exists) {
            $student->forceFill(['name' => 'Demo Shopper', 'role' => Role::Student, 'password' => Str::random(40)]);
        }
        $student->forceFill(['email_verified_at' => $student->email_verified_at ?? now()])->save();

        return $student;
    }

    /** @return list<OrderItem> the new order's lines */
    private function order(Merchant $shop, User $student, $foods, CarbonImmutable $paidAt): array
    {
        $picks = [];
        $want = min($this->rng->getInt(1, 3), $foods->count());
        while (count($picks) < $want) {
            $picks[$this->rng->getInt(0, $foods->count() - 1)] = true;
        }
        $lines = collect(array_keys($picks))->map(fn ($i) => $foods[$i])->map(function ($food) { // by position: Eloquent's only() filters by id
            $quantity = $this->rng->getInt(1, 3);

            return ['food_id' => $food->id, 'name' => $food->name, 'unit_price_sen' => $food->price_sen,
                'quantity' => $quantity, 'line_total_sen' => $food->price_sen * $quantity];
        });
        $order = Order::query()->create([
            'code' => OrderCode::unique(), 'user_id' => $student->id, 'merchant_id' => $shop->id,
            'status' => OrderStatus::Collected, 'total_sen' => $lines->sum('line_total_sen'),
            'expires_at' => $paidAt->addMinutes(config('studyfuel.order_ttl_minutes')),
            'paid_at' => $paidAt, 'preparing_at' => $paidAt->addMinute(), 'marked_ready_at' => $paidAt->addMinutes(8),
            'collected_at' => $paidAt->addMinutes(12), 'pickup_token' => Order::newPickupToken(),
        ]);

        return $order->items()->createMany($lines->all())->each->setRelation('order', $order)->all();
    }

    /** About 15 ratings, spread evenly over the lines; every other one has a comment. @param list<\App\Models\OrderItem> $items */
    private function rate(array $items, User $student): void
    {
        $step = max(1, intdiv(count($items), 15));
        for ($i = 0; $i < count($items) && $i / $step < 15; $i += $step) {
            $at = $items[$i]->order->collected_at;
            FoodRating::query()->forceCreate([
                'order_item_id' => $items[$i]->id, 'user_id' => $student->id, 'food_id' => $items[$i]->food_id,
                'stars' => $this->rng->getInt(3, 5), 'comment' => $i % 2 === 0 ? self::COMMENTS[$this->rng->getInt(0, 3)] : null,
                'created_at' => $at, 'updated_at' => $at,
            ]);
        }
    }
}
