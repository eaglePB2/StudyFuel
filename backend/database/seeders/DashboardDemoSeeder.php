<?php

namespace Database\Seeders;

use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\Order;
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
 * Dev-only (docs/admin/af-p4-notes.md): five fictional shops with about 100 days of orders for the admin dashboard, a few of them
 * refunded. Run by hand, never from DatabaseSeeder; needs nothing else. Idempotent: it removes the demo students' orders and
 * rebuilds them from a fixed random seed, and finds the shops and foods by name. No payments, no stock changes.
 */
class DashboardDemoSeeder extends Seeder
{
    private Randomizer $rng;

    private const DAYS = 100;

    private const STUDENTS = 14;

    /** Local hours, busy ones repeated so they are picked more often. */
    private const HOURS = [8, 8, 9, 9, 10, 11, 12, 12, 12, 13, 13, 14, 15, 16, 17, 18, 19];

    /** name, owner email, listed, sells from this many days ago (to today, or `until` days ago), orders a day (min, max), foods [name, price in sen]. */
    private const SHOPS = [
        ['Noodle House (demo)', 'dash-demo-noodles@studyfuel.test', true, 99, 0, [5, 14], [['Curry mee', 850], ['Wantan mee', 700], ['Iced lemon tea', 300]]],
        ['Rice Bowl (demo)', 'dash-demo-rice@studyfuel.test', true, 99, 0, [3, 9], [['Chicken rice', 650], ['Nasi lemak', 550], ['Teh tarik', 280]]],
        ['Tea Stand (demo)', 'dash-demo-tea@studyfuel.test', true, 45, 0, [1, 5], [['Milk tea', 450], ['Brown sugar boba', 620]]],
        ['Quiet Corner (demo)', 'dash-demo-quiet@studyfuel.test', true, null, null, [0, 0], [['Toast set', 500]]], // listed, never sold
        ['Old Kitchen (demo)', 'dash-demo-old@studyfuel.test', false, 99, 55, [2, 6], [['Fried noodles', 750], ['Soup of the day', 600]]], // hidden, older sales
    ];

    public function run(): void
    {
        if (! app()->environment(['local', 'testing'])) {
            throw new RuntimeException('DashboardDemoSeeder only runs when APP_ENV is local or testing.');
        }

        $students = $this->students();
        $shops = array_map(fn (array $s) => [$this->shop($s), $s], self::SHOPS);

        DB::transaction(function () use ($students, $shops) {
            Order::query()->whereIn('user_id', array_map(fn (User $u) => $u->id, $students))->delete(); // lines cascade

            $this->rng = new Randomizer(new Mt19937(20261210)); // local: the global mt_rand state stays untouched
            $now = CarbonImmutable::now(config('studyfuel.timezone'));
            foreach ($shops as [$shop, $spec]) {
                $this->orders($shop, $spec, $students, $now);
            }
        });
    }

    /** @return list<User> */
    private function students(): array
    {
        return array_map(function (int $n) {
            $student = User::firstOrNew(['email' => "dash-demo-student-$n@studyfuel.test"]);
            if (! $student->exists) {
                $student->forceFill(['name' => "Demo Student $n", 'role' => Role::Student, 'password' => Str::random(40)]);
            }

            $student->forceFill(['email_verified_at' => $student->email_verified_at ?? now()])->save();

            return $student;
        }, range(1, self::STUDENTS));
    }

    /** The shop (with its foods) of a SHOPS row, created on the first run. @param array<int, mixed> $spec */
    private function shop(array $spec): Merchant
    {
        [$name, $email, $listed] = $spec;
        $owner = User::firstOrNew(['email' => $email]);
        if (! $owner->exists) {
            $owner->forceFill(['name' => $name.' owner', 'role' => Role::Merchant, 'password' => Str::random(40)]);
        }
        $owner->forceFill(['email_verified_at' => $owner->email_verified_at ?? now()])->save();

        $shop = Merchant::query()->firstOrNew(['name' => $name]);
        $shop->forceFill(['user_id' => $owner->id, 'is_active' => $listed, 'unlisted_reason' => $listed ? null : 'Demo: hidden by an admin'])->save();
        foreach ($spec[6] as [$food, $price]) {
            Food::query()->firstOrCreate(['merchant_id' => $shop->id, 'name' => $food], ['price_sen' => $price, 'stock' => 50, 'is_active' => true]);
        }

        return $shop;
    }

    /**
     * @param  array<int, mixed>  $spec
     * @param  list<User>  $students
     */
    private function orders(Merchant $shop, array $spec, array $students, CarbonImmutable $now): void
    {
        [, , , $from, $until, [$min, $max]] = $spec;
        if ($from === null) {
            return;
        }
        $foods = $shop->foods()->orderBy('id')->get();
        for ($d = $from; $d >= $until; $d--) {
            for ($n = $this->rng->getInt($min, $max); $n > 0; $n--) {
                $paidAt = $now->startOfDay()->subDays($d)->setTime(self::HOURS[$this->rng->getInt(0, count(self::HOURS) - 1)], $this->rng->getInt(0, 59), $this->rng->getInt(0, 59));
                if ($paidAt->greaterThan($now)) {
                    continue;
                }
                $this->order($shop, $foods, $students[$this->rng->getInt(0, count($students) - 1)], $paidAt->utc(), $now, $this->rng->getInt(1, 40) === 1);
            }
        }
    }

    /** One order of 1 to 3 lines; a refunded one keeps its token and gets refunded_at a few hours after paying (never in the future). */
    private function order(Merchant $shop, $foods, User $student, CarbonImmutable $paidAt, CarbonImmutable $now, bool $refunded): void
    {
        $picks = [];
        $want = $this->rng->getInt(1, min(3, $foods->count()));
        while (count($picks) < $want) {
            $picks[$this->rng->getInt(0, $foods->count() - 1)] = true; // distinct foods: one line per food; one seeded Randomizer only
        }
        $lines = collect(array_keys($picks))->map(function (int $i) use ($foods) {
            $food = $foods[$i];
            $quantity = $this->rng->getInt(1, 3);

            return ['food_id' => $food->id, 'name' => $food->name, 'unit_price_sen' => $food->price_sen, 'quantity' => $quantity, 'line_total_sen' => $food->price_sen * $quantity];
        });
        $refundedAt = $paidAt->addHours($this->rng->getInt(1, 30));
        $refunded = $refunded && $refundedAt->lessThanOrEqualTo($now);

        $order = Order::query()->create([
            'code' => OrderCode::unique(), 'user_id' => $student->id, 'merchant_id' => $shop->id,
            'status' => $refunded ? OrderStatus::Refunded : OrderStatus::Collected, 'total_sen' => $lines->sum('line_total_sen'),
            'expires_at' => $paidAt->addMinutes(config('studyfuel.order_ttl_minutes')),
            'paid_at' => $paidAt, 'preparing_at' => $paidAt->addMinute(), 'marked_ready_at' => $paidAt->addMinutes(8),
            'collected_at' => $paidAt->addMinutes(12), 'pickup_token' => Order::newPickupToken(),
            'refunded_at' => $refunded ? $refundedAt : null, 'refund_reason' => $refunded ? 'Demo refund: the food was cold.' : null,
        ]);
        $order->items()->createMany($lines->all());
    }
}
