<?php

namespace Database\Seeders;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Enums\Role;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\Tag;
use App\Models\User;
use App\Support\OrderCode;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Random\Engine\Mt19937;
use Random\Randomizer;
use RuntimeException;

/**
 * The base world of the demo-video footage (php artisan studyfuel:demo-footage). Fictional only: invented stalls, people
 * on @footage.example, generated pictures (abstract plates drawn with GD, no photos of anything real). Meant for an empty database (the command runs migrate:fresh first). One seeded
 * Randomizer, so the shape is the same on every run (codes and pickup tokens stay random). Never touches the real demo data.
 */
class DemoFootageSeeder extends Seeder
{
    public const DOMAIN = 'footage.example';

    public const STUDENT_EMAIL = 'student@footage.example';

    public const PARTNER_EMAIL = 'partner@footage.example';

    public const ADMIN_EMAIL = 'admin@footage.example';

    public const BANYAN = 'Banyan Bites';

    /** Fictional local demo data, safe to document. The admin password comes only from config. */
    public const PASSWORD = 'demo-footage-pass';

    public const FIXED_CODE = 'SF-LUNCH2';

    /** Minutes after payment that each step is stamped. */
    private const STEP_MINUTES = ['preparing' => 1, 'ready' => 8, 'collected' => 12];

    /** Local hours, busy ones repeated. */
    private const HOURS = [8, 8, 9, 9, 10, 11, 12, 12, 12, 13, 13, 13, 14, 15, 16, 17, 18];

    private const COMMENTS = ['Hot and fresh, lovely.', 'Great portion for the price.', 'Quick pickup, tasty.', 'A little salty but good.', 'Will order again.', 'Best lunch near the library.'];

    private const STUDENTS = ['Aiman Hakim', 'Bella Ong', 'Chen Wei Jie', 'Dewi Lestari', 'Elias Tan', 'Farah Nabila', 'Gopal Menon', 'Hana Yusof', 'Irfan Malik', 'Jia Hui Lim', 'Kavita Nair', 'Luqman Aziz', 'Maya Chong', 'Nadia Rosli'];

    /** stall => [owner, description, address, phone, foods: [name, price_sen, tags]] */
    private const STALLS = [
        self::BANYAN => ['partner', 'Rice sets and grilled snacks under the old banyan tree.', 'Fictional Court, stall 1', '+60312340001', [
            ['Banyan Chicken Rice', 850, ['rice', 'chicken']], ['Smoky Beef Rice Bowl', 1200, ['rice']], ['Sambal Egg Rice', 700, ['rice', 'spicy']],
            ['Garden Veggie Wrap', 650, ['vegetarian', 'snacks']], ['Grilled Satay Set', 950, ['chicken', 'snacks']], ['Coconut Pudding', 400, ['dessert']], ['Iced Barley', 300, ['drinks']], ['Pandan Cake Slice', 450, ['dessert']],
        ]],
        'Lantern Noodles' => ['lantern', 'Hand-pulled noodles and soups.', 'Fictional Court, stall 2', '+60312340002', [
            ['Spicy Dry Noodles', 900, ['noodles', 'spicy']], ['Lantern Wonton Soup', 850, ['noodles']], ['Beef Brisket Noodles', 1300, ['noodles']], ['Vegetable Pan Mee', 750, ['noodles', 'vegetarian']],
            ['Chilli Oil Dumplings', 800, ['snacks', 'spicy']], ['Chicken Noodle Soup', 800, ['noodles', 'chicken']], ['Chrysanthemum Tea', 300, ['drinks']],
        ]],
        'Saffron Grill' => ['saffron', 'Charcoal grill and spiced rice.', 'Fictional Court, stall 3', '+60312340003', [
            ['Saffron Chicken Plate', 1100, ['rice', 'chicken']], ['Lamb Kebab Wrap', 1250, ['snacks']], ['Spiced Lentil Bowl', 750, ['vegetarian', 'spicy']], ['Grilled Fish Rice', 1150, ['rice']],
            ['Cumin Fries', 550, ['snacks', 'vegetarian']], ['Mango Lassi', 500, ['drinks', 'dessert']], ['Charred Corn Cup', 450, ['snacks', 'vegetarian']],
        ]],
        'Tidal Tea Bar' => ['tidal', 'Tea, coffee and small bites.', 'Fictional Court, stall 4', '+60312340004', [
            ['Tidal Milk Tea', 550, ['drinks']], ['Cold Brew Coffee', 650, ['coffee', 'drinks']], ['Jasmine Green Tea', 450, ['drinks']], ['Brown Sugar Latte', 700, ['coffee', 'drinks']],
            ['Egg Sandwich', 600, ['breakfast', 'snacks']], ['Butter Toast', 400, ['breakfast']], ['Oat Cookie', 350, ['dessert', 'snacks']], ['Lemon Honey Soda', 500, ['drinks']],
        ]],
        'Maple Bakehouse' => ['maple', 'Fresh bakes from a tiny oven.', 'Fictional Court, stall 5', '+60312340005', [
            ['Maple Cinnamon Roll', 550, ['breakfast', 'dessert']], ['Cheese Croissant', 600, ['breakfast', 'snacks']], ['Chicken Pie', 750, ['chicken', 'snacks']], ['Sourdough Toastie', 850, ['breakfast']],
            ['Blueberry Muffin', 500, ['dessert']], ['Kaya Bun', 350, ['breakfast', 'dessert']], ['Veggie Quiche', 800, ['vegetarian']], ['Hot Chocolate', 550, ['drinks']],
        ]],
    ];

    private Randomizer $rng;

    private int $count = 0;

    public function run(): void
    {
        $adminPassword = config('studyfuel.admin_demo_password')
            ?: throw new RuntimeException('Set ADMIN_DEMO_PASSWORD (config studyfuel.admin_demo_password): the footage admin has no default password.');
        $this->rng = new Randomizer(new Mt19937(20261211));

        $this->user('Footage Admin', self::ADMIN_EMAIL, Role::Admin, $adminPassword, ['is_super_admin' => true]);
        $this->user('Mei Lin Tan', self::STUDENT_EMAIL, Role::Student);
        $students = array_map(fn (string $name) => $this->user($name, Str::slug($name, '.').'@'.self::DOMAIN, Role::Student, Str::random(40)), self::STUDENTS);

        $tags = [];
        foreach (['rice', 'noodles', 'chicken', 'vegetarian', 'drinks', 'dessert', 'snacks', 'spicy', 'breakfast', 'coffee'] as $name) {
            $tags[$name] = Tag::firstOrCreate(['slug' => $name], ['name' => $name]);
        }

        foreach (self::STALLS as $name => [$owner, $description, $address, $phone, $menu]) {
            $shop = $this->shop($name, $owner, $description, $address, $phone, $menu, $tags);
            $this->history($shop, $students, $name === self::BANYAN ? [28, 6, 14] : [21, 3, 8]);
        }

        $this->fixedOrder($students[0]);
        $this->rate();
    }

    /**
     * One order with timestamps that fit its status. `$capture` adds the fake-gateway payment the admin panel can refund
     * (same row as studyfuel:demo-refunded-order); a refunded order always has one, already refunded.
     *
     * @param  list<array{0: Food, 1: int}>  $lines
     */
    public static function makeOrder(Merchant $shop, User $user, array $lines, OrderStatus $status, CarbonImmutable $paidAt, bool $capture = false, ?string $code = null): Order
    {
        $paidAt = $paidAt->utc(); // stored as given, so UTC
        $total = array_sum(array_map(fn ($l) => $l[0]->price_sen * $l[1], $lines));
        $stamps = ['paid_at' => $paidAt];
        $reached = $status === OrderStatus::Refunded ? OrderStatus::Collected : $status;
        foreach (OrderStatus::Paid->stepsTo($reached) as $step) {
            $stamps[$step->timestampColumn()] = $paidAt->addMinutes(self::STEP_MINUTES[$step->value]);
        }
        if ($status === OrderStatus::Refunded) {
            $stamps += ['refunded_at' => $paidAt->addHour(), 'refund_reason' => 'Demo: the stall ran out of rice'];
        }

        $order = Order::query()->create([
            'code' => $code ?? OrderCode::unique(), 'user_id' => $user->id, 'merchant_id' => $shop->id, 'status' => $status, 'total_sen' => $total,
            'expires_at' => $paidAt->addMinutes(config('studyfuel.order_ttl_minutes')), 'pickup_token' => Order::newPickupToken(),
        ] + $stamps);
        $order->items()->createMany(array_map(fn ($l) => [
            'food_id' => $l[0]->id, 'name' => $l[0]->name, 'unit_price_sen' => $l[0]->price_sen, 'quantity' => $l[1], 'line_total_sen' => $l[0]->price_sen * $l[1],
        ], $lines));
        if ($capture || $status === OrderStatus::Refunded) {
            $order->payment()->create([
                'driver' => 'fake', 'provider_order_id' => 'DEMO-'.strtoupper(bin2hex(random_bytes(6))), 'status' => PaymentStatus::Captured,
                'amount_sen' => $total, 'captured_at' => $paidAt, 'capture_id' => 'DEMO-CAP-'.strtoupper(bin2hex(random_bytes(6))),
            ]);
        }
        if ($status === OrderStatus::Refunded) {
            $order->payment->update(['status' => PaymentStatus::Refunded, 'refund_id' => 'DEMO-REF-'.strtoupper(bin2hex(random_bytes(4))), 'refund_status' => 'COMPLETED', 'refunded_at' => $stamps['refunded_at']]);
        }

        return $order;
    }

    /** @param array<string, mixed> $extra role-level attributes that are not mass-assignable */
    private function user(string $name, string $email, Role $role, string $password = self::PASSWORD, array $extra = []): User
    {
        $user = new User(['name' => $name, 'email' => $email, 'phone' => '+6019'.str_pad((string) $this->rng->getInt(1000000, 9999999), 7, '0'), 'password' => $password]);
        $user->forceFill(['role' => $role, 'email_verified_at' => now()] + $extra)->save(); // `role` is deliberately not mass-assignable

        return $user;
    }

    /**
     * A fictional 800x800 picture (a plate of coloured blobs on a tinted ground) for a food or a stall, drawn with GD from the
     * name, so it is the same on every run. Stored like a partner upload (local disk, served by /media).
     */
    private static function picture(string $dir, string $name): string
    {
        $rng = new Randomizer(new Mt19937(crc32($name)));
        $im = imagecreatetruecolor(800, 800);
        $hue = $rng->getInt(0, 359);
        for ($y = 0; $y < 800; $y += 4) { // vertical gradient, light to a little darker
            $c = self::hsl($hue, 45, 88 - intdiv($y, 40));
            imagefilledrectangle($im, 0, $y, 800, $y + 3, imagecolorallocate($im, ...$c));
        }
        imagefilledellipse($im, 400, 430, 620, 620, imagecolorallocate($im, 255, 255, 255)); // plate
        imagefilledellipse($im, 400, 430, 520, 520, imagecolorallocate($im, ...self::hsl($hue, 30, 94)));
        for ($i = 0; $i < 9; $i++) { // the food
            $c = self::hsl(($hue + $rng->getInt(20, 160)) % 360, $rng->getInt(55, 80), $rng->getInt(42, 62));
            $r = $rng->getInt(70, 150);
            imagefilledellipse($im, $rng->getInt(250, 550), $rng->getInt(280, 580), $r, intdiv($r * 3, 4), imagecolorallocate($im, ...$c));
        }
        ob_start();
        imagejpeg($im, null, 85);
        $h = md5($name); // the media route only serves UUID-shaped names
        $path = "$dir/".substr($h, 0, 8).'-'.substr($h, 8, 4).'-'.substr($h, 12, 4).'-'.substr($h, 16, 4).'-'.substr($h, 20, 12).'.jpg';
        Storage::disk('local')->put($path, ob_get_clean());

        return $path;
    }

    /** @return array{0: int, 1: int, 2: int} RGB of an HSL colour (h 0-359, s and l in percent) */
    private static function hsl(int $h, int $s, int $l): array
    {
        $s /= 100;
        $l /= 100;
        $a = $s * min($l, 1 - $l);
        $f = function (int $n) use ($h, $l, $a): int {
            $k = fmod($n + $h / 30, 12);

            return (int) round(255 * ($l - $a * max(-1, min($k - 3, 9 - $k, 1))));
        };

        return [$f(0), $f(8), $f(4)];
    }

    /** @param array<string, Tag> $tags */
    private function shop(string $name, string $owner, string $description, string $address, string $phone, array $menu, array $tags): Merchant
    {
        $ownerUser = $owner === 'partner' ? $this->user('Raj Kumar', self::PARTNER_EMAIL, Role::Merchant) : $this->user(ucfirst($owner).' Owner', "owner.{$owner}@".self::DOMAIN, Role::Merchant);
        $shop = Merchant::query()->create([
            'user_id' => $ownerUser->id, 'name' => $name, 'description' => $description, 'address' => $address, 'phone' => $phone,
            'email' => Str::slug($name).'@'.self::DOMAIN, 'is_active' => true,
            'image_path' => self::picture('merchants', $name),
        ]);
        // Open at every moment of every day, so a recording never meets a closed stall.
        $shop->hours()->createMany(array_map(fn (int $weekday) => ['weekday' => $weekday, 'opens_at' => '00:00', 'closes_at' => '23:59:59'], range(1, 7)));
        foreach ($menu as [$food, $price, $foodTags]) {
            Food::query()->create(['merchant_id' => $shop->id, 'name' => $food, 'description' => $food.'.', 'price_sen' => $price, 'stock' => 200, 'is_active' => true, 'image_path' => self::picture('foods', $shop->name.$food)])
                ->tags()->sync(array_map(fn (string $t) => $tags[$t]->id, $foodTags));
        }

        return $shop;
    }

    /**
     * Collected orders (every 37th refunded) for the last `$days` days, today included but never in the future.
     *
     * @param  list<User>  $students
     * @param  array{0: int, 1: int, 2: int}  $shape days, min and max orders a day
     */
    private function history(Merchant $shop, array $students, array $shape): void
    {
        [$days, $min, $max] = $shape;
        $foods = $shop->foods()->orderBy('id')->get()->all();
        $now = CarbonImmutable::now(config('studyfuel.timezone'));
        for ($d = $days - 1; $d >= 0; $d--) {
            for ($n = $this->rng->getInt($min, $max); $n > 0; $n--) {
                $paidAt = $now->startOfDay()->subDays($d)->setTime(self::HOURS[$this->rng->getInt(0, count(self::HOURS) - 1)], $this->rng->getInt(0, 59), $this->rng->getInt(0, 59));
                if ($paidAt->greaterThan($now->subMinutes(15))) {
                    continue; // its steps would land in the future
                }
                $status = ++$this->count % 37 === 0 && $paidAt->lessThan($now->subMinutes(70)) ? OrderStatus::Refunded : OrderStatus::Collected; // the refund is stamped an hour after payment
                self::makeOrder($shop, $students[$this->rng->getInt(0, count($students) - 1)], $this->lines($foods), $status, $paidAt);
            }
        }
    }

    /** @param list<Food> $foods @return list<array{0: Food, 1: int}> */
    private function lines(array $foods): array
    {
        return array_map(fn (int $i) => [$foods[$i], $this->rng->getInt(1, 3)], $this->rng->pickArrayKeys($foods, $this->rng->getInt(1, 3)));
    }

    /** The order the admin search shot looks up. */
    private function fixedOrder(User $student): void
    {
        $shop = Merchant::query()->where('name', self::BANYAN)->firstOrFail();
        $foods = $shop->foods()->orderBy('id')->take(2)->get();
        $paidAt = CarbonImmutable::now(config('studyfuel.timezone'))->subDay()->setTime(12, 30);
        self::makeOrder($shop, $student, [[$foods[0], 1], [$foods[1], 2]], OrderStatus::Collected, $paidAt, false, self::FIXED_CODE);
    }

    /** About 40 ratings on Banyan lines, spread evenly; each food's cached average is refreshed after. */
    private function rate(): void
    {
        $items = Order::query()->whereHas('merchant', fn ($m) => $m->where('name', self::BANYAN))->where('status', OrderStatus::Collected)
            ->with('items')->orderBy('id')->get()->flatMap(fn (Order $o) => $o->items->each->setRelation('order', $o));
        $step = max(1, intdiv($items->count(), 40));
        foreach ($items->values()->filter(fn ($_, $i) => $i % $step === 0)->take(40) as $item) {
            FoodRating::query()->forceCreate([
                'order_item_id' => $item->id, 'user_id' => $item->order->user_id, 'food_id' => $item->food_id,
                'stars' => [3, 4, 4, 5, 5, 5, 4, 5, 5, 3][$this->rng->getInt(0, 9)], 'comment' => $this->rng->getInt(0, 1) ? self::COMMENTS[$this->rng->getInt(0, 5)] : null,
                'created_at' => $item->order->collected_at, 'updated_at' => $item->order->collected_at,
            ]);
        }
        Food::query()->whereHas('merchant', fn ($m) => $m->where('name', self::BANYAN))->get()->each->refreshRating();
    }
}
