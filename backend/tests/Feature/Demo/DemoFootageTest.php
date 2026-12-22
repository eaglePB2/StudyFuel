<?php

use App\Enums\OrderStatus;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Support\OpeningHours;
use Carbon\CarbonImmutable;
use Database\Seeders\DemoFootageSeeder;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

/** The seeder alone (the command's `base` runs migrate:fresh, which would break the RefreshDatabase transaction). */
function footageSeed(): void
{
    Storage::fake('local'); // the seeder writes about 42 pictures: never into the real storage folder
    config(['studyfuel.admin_demo_password' => 'footage-admin-pass']);
    (new DemoFootageSeeder)->run();
}

/** Runs `studyfuel:demo-footage` as if local with DEMO_FOOTAGE_ALLOW set (or not); returns [exit code, last stdout line]. */
function footageRun(string $state, string $allow = '1'): array
{
    $env = app()['env'];
    app()['env'] = 'local';
    putenv("DEMO_FOOTAGE_ALLOW={$allow}");
    try {
        $code = Artisan::call('studyfuel:demo-footage', ['state' => $state]);
        $lines = array_values(array_filter(explode("\n", trim(Artisan::output()))));

        return [$code, end($lines)];
    } finally {
        putenv('DEMO_FOOTAGE_ALLOW');
        app()['env'] = $env;
    }
}

function footageJson(string $state): array
{
    [$code, $line] = footageRun($state);
    expect($code)->toBe(0);

    return json_decode($line, true, flags: JSON_THROW_ON_ERROR);
}

function footageBanyan(): Merchant
{
    return Merchant::where('name', DemoFootageSeeder::BANYAN)->firstOrFail();
}

/** @return list<string> statuses of the live (paid, preparing, ready) orders at Banyan Bites */
function footageLive(): array
{
    return Order::where('merchant_id', footageBanyan()->id)->whereIn('status', array_map(fn ($s) => $s->value, OrderStatus::active()))->orderBy('id')->pluck('status')->map->value->all();
}

it('seeds five always-open stalls with a full menu each', function () {
    footageSeed();

    $shops = Merchant::where('is_active', true)->get();
    expect($shops)->toHaveCount(5);
    $tz = config('studyfuel.timezone');
    foreach ($shops as $shop) {
        expect($shop->hours)->toHaveCount(7)
            ->and($shop->foods()->where('is_active', true)->where('stock', '>', 0)->whereBetween('price_sen', [200, 1500])->count())->toBeGreaterThanOrEqual(7);
        foreach (['00:00:00', '12:00:00', '23:59:30'] as $time) {
            expect(OpeningHours::isOpen($shop->hours, CarbonImmutable::parse("2026-12-14 {$time}", $tz), $tz))->toBeTrue();
        }
    }
});

it('seeds a history for both dashboards, only by the other students, plus the fixed order', function () {
    footageSeed();

    $banyan = footageBanyan();
    $days = Order::where('merchant_id', $banyan->id)->pluck('paid_at')->map(fn ($t) => $t->setTimezone(config('studyfuel.timezone'))->toDateString())->unique();
    expect(Order::count())->toBeGreaterThanOrEqual(300)
        ->and($days->count())->toBeGreaterThanOrEqual(14)
        ->and(Order::where('status', OrderStatus::Refunded)->count())->toBeGreaterThan(0)
        ->and(Order::whereNotIn('status', [OrderStatus::Collected, OrderStatus::Refunded])->count())->toBe(0)
        ->and(Order::whereHas('user', fn ($u) => $u->where('email', DemoFootageSeeder::STUDENT_EMAIL))->count())->toBe(0)
        ->and(Order::where('collected_at', '>', now())->count())->toBe(0)
        ->and(Order::where('code', DemoFootageSeeder::FIXED_CODE)->where('merchant_id', $banyan->id)->where('status', OrderStatus::Collected)->exists())->toBeTrue()
        ->and(DB::table('food_ratings')->count())->toBeGreaterThanOrEqual(30);
});

it('creates only fictional accounts, and the admin only with a configured password', function () {
    footageSeed();

    expect(User::where('email', 'not like', '%@'.DemoFootageSeeder::DOMAIN)->count())->toBe(0)
        ->and(User::where('email', DemoFootageSeeder::ADMIN_EMAIL)->firstOrFail())->is_super_admin->toBeTrue()
        ->and(User::whereNull('email_verified_at')->count())->toBe(0)
        ->and(footageBanyan()->user->email)->toBe(DemoFootageSeeder::PARTNER_EMAIL);

    config(['studyfuel.admin_demo_password' => null]);
    expect(fn () => (new DemoFootageSeeder)->run())->toThrow(RuntimeException::class, 'ADMIN_DEMO_PASSWORD');
});

it('builds each state, again and again, in any order', function () {
    footageSeed();
    $student = User::where('email', DemoFootageSeeder::STUDENT_EMAIL)->firstOrFail();
    $total = Order::count();

    for ($round = 0; $round < 2; $round++) {
        $s05 = footageJson('s05');
        expect(array_keys($s05))->toBe(['id', 'code', 'token'])
            ->and(Order::where('user_id', $student->id)->count())->toBe(1)
            ->and(Order::where('code', $s05['code'])->first())->status->toBe(OrderStatus::Paid)
            ->and(footageLive())->toBe(['paid']);

        $s06 = footageJson('s06');
        expect(Order::where('code', $s06['code'])->first())->status->toBe(OrderStatus::Ready)->pickup_token->toBe($s06['token'])
            ->and(Order::where('user_id', $student->id)->count())->toBe(1)
            ->and(footageLive())->toBe(['ready']);

        $s07 = footageJson('s07');
        $order = Order::where('code', $s07['code'])->firstOrFail();
        expect(array_keys($s07))->toBe(['id', 'code'])
            ->and($order)->status->toBe(OrderStatus::Collected)
            ->and($order->items)->toHaveCount(2)
            ->and($order->items->first()->rating)->toBeNull()
            ->and($order->collected_at->greaterThan(now()->subHour()))->toBeTrue()
            ->and(footageLive())->toBe([]);

        expect(footageJson('s08'))->toBe([])
            ->and(Order::where('user_id', $student->id)->count())->toBe(0)
            ->and(footageLive())->toBe([]);

        $codes = footageJson('s09')['codes'];
        expect($codes)->toHaveCount(3)
            ->and(Order::whereIn('code', $codes)->distinct('user_id')->count('user_id'))->toBe(3)
            ->and(footageLive())->toBe(['paid', 'paid', 'paid']);

        $s10 = footageJson('s10');
        expect(array_keys($s10))->toBe(['id', 'code'])
            ->and(footageLive())->toBe(['preparing']);

        $s11 = footageJson('s11');
        expect(Order::where('code', $s11['code'])->first())->pickup_token->toBe($s11['token'])
            ->and(footageLive())->toBe(['ready']);

        $s16 = footageJson('s16');
        $refundable = Order::where('code', $s16['code'])->firstOrFail();
        expect(array_keys($s16))->toBe(['id', 'code'])
            ->and($refundable)->status->toBe(OrderStatus::Paid)
            ->and($refundable->payment->capture_id)->not->toBeNull()
            ->and($refundable->user_id)->not->toBe($student->id)
            ->and(footageLive())->toBe(['paid']);

        foreach (['clean', 's01', 's03', 's17'] as $alias) {
            expect(footageJson($alias))->toBe([])->and(footageLive())->toBe([]);
        }
        expect(Order::count())->toBe($total) // the history is never touched
            ->and(Order::where('code', DemoFootageSeeder::FIXED_CODE)->exists())->toBeTrue();
    }
});

it('refuses without the allow flag, outside local, for an unknown state, and without a base', function () {
    footageSeed();

    expect(footageRun('s05', '0')[0])->toBe(1)->and(Order::where('user_id', User::where('email', DemoFootageSeeder::STUDENT_EMAIL)->value('id'))->count())->toBe(0);

    putenv('DEMO_FOOTAGE_ALLOW=1'); // APP_ENV is "testing" here
    expect(Artisan::call('studyfuel:demo-footage', ['state' => 's05']))->toBe(1);
    putenv('DEMO_FOOTAGE_ALLOW');

    expect(footageRun('s99')[0])->toBe(1);

    User::query()->update(['email' => DB::raw("'x' || id || '@footage.example'")]);
    expect(footageRun('s05')[0])->toBe(1);
});

it('refuses `base` without the flag, outside local, and on a database with real users (nothing is wiped)', function () {
    $real = User::factory()->create(['email' => 'real@student.example.edu']);

    [$code, $line] = footageRun('base', '0'); // the flag is missing: the environment guard refuses
    expect($code)->toBe(1)->and($line)->toContain('needs APP_ENV=local');

    [$code, $line] = footageRun('base'); // local and flagged: only the database guard stands between the command and migrate:fresh
    expect($code)->toBe(1)->and($line)->toContain('not @footage.example')
        ->and(User::find($real->id))->not->toBeNull();
});

it('gives every stall and every food a generated picture that the media route can serve', function () {
    footageSeed();

    $paths = Merchant::pluck('image_path')->merge(Food::pluck('image_path'));
    expect($paths->count())->toBeGreaterThan(30)->and($paths->filter()->count())->toBe($paths->count());
    foreach ($paths as $path) {
        expect($path)->toMatch('#^(foods|merchants)/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.jpg$#');
        expect(Storage::disk('local')->exists($path))->toBeTrue();
    }
});

it('lets S08 add its student on a domain the base wipe guard accepts', function () {
    $shop = mkShop();
    mkFood($shop, ['stock' => 5]);
    config(['studyfuel.dev_demo_student_email' => 'demo-student@'.DemoFootageSeeder::DOMAIN]); // what compose.rec.yml sets

    test()->postJson('/dev/partner/demo-order', ['merchant_email' => $shop->user->email], ['Accept' => 'text/html'])->assertCreated();

    expect(User::where('email', 'not like', '%@'.DemoFootageSeeder::DOMAIN)->where('id', '!=', $shop->user->id)->exists())->toBeFalse()
        ->and(User::where('email', 'demo-student@'.DemoFootageSeeder::DOMAIN)->count())->toBe(1);
});

it('pins the fake payment driver and empty gateway keys on the recording stack app and queue', function () {
    $file = base_path('../tools/demo-footage/compose.rec.yml');
    $root = dirname($file, 3);
    if (! is_file($file)) {
        test()->markTestSkipped('the dev container mounts only backend/: copy tools/ and docker-compose.yml next to it to run this'); // shortcut: skipped in the stock container, so run it by hand after changing compose.rec.yml
    }
    $yaml = file_get_contents($file); // no YAML parser in the dependencies: the anchor is shared by both services, so text checks cover both
    foreach (['PAYMENT_DRIVER: fake', 'STRIPE_SECRET: ""', 'STRIPE_WEBHOOK_SECRET: ""', 'PAYPAL_CLIENT_ID: ""', 'PAYPAL_CLIENT_SECRET: ""', 'DEV_DEMO_STUDENT_EMAIL: demo-student@'.DemoFootageSeeder::DOMAIN] as $line) {
        expect($yaml)->toContain($line);
    }
    expect(preg_match_all('/^    environment: \*rec-env$/m', $yaml))->toBe(2); // app and queue
    expect(file_get_contents($root.'/docker-compose.yml'))->not->toContain('PAYMENT_DRIVER'); // the dev stack is untouched
});
