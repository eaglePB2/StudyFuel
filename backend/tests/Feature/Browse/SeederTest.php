<?php

use App\Enums\Role;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\MerchantHour;
use App\Models\Tag;
use App\Models\User;
use Carbon\CarbonImmutable;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Support\Facades\DB;

function seedTwice($test): void
{
    $test->seed(DatabaseSeeder::class);
    $test->seed(DatabaseSeeder::class);
}

it('seeds 4 active and 1 inactive demo merchants, idempotently', function () {
    seedTwice($this);

    expect(Merchant::count())->toBe(5)
        ->and(Merchant::where('is_active', true)->count())->toBe(4)
        ->and(Merchant::where('is_active', false)->pluck('name')->all())->toBe(['Closed Kitchen (demo)'])
        ->and(Merchant::pluck('name')->every(fn ($n) => str_contains($n, '(demo)')))->toBeTrue()
        ->and(Food::count())->toBe(20)
        ->and(Tag::count())->toBeBetween(8, 12)
        ->and(MerchantHour::count())->toBe(DB::table('merchant_hours')->select('merchant_id', 'weekday')->distinct()->get()->count());
});

it('gives the seeded merchant user exactly one shop and every shop its own merchant account', function () {
    seedTwice($this);

    $owner = User::where('email', 'merchant@studyfuel.test')->first();
    expect($owner->merchant)->not->toBeNull()
        ->and(Merchant::where('user_id', $owner->id)->count())->toBe(1);

    foreach (Merchant::with('user')->get() as $shop) {
        expect($shop->user->role)->toBe(Role::Merchant)
            ->and($shop->user->hasVerifiedEmail())->toBeTrue();
    }
    expect(Merchant::distinct()->count('user_id'))->toBe(5);
});

it('covers every state: inactive food, sold-out food, no images, no ratings', function () {
    seedTwice($this);

    expect(Food::where('is_active', false)->count())->toBe(1)
        ->and(Food::where('is_active', true)->where('stock', 0)->count())->toBe(1)
        ->and(Food::whereNotNull('image_path')->count())->toBe(0)
        ->and(Merchant::whereNotNull('image_path')->count())->toBe(0)
        ->and(Food::where('rating_count', '!=', 0)->orWhere('rating_average', '!=', 0)->count())->toBe(0);
});

it('has a shop on a lunch break and one open all day', function () {
    seedTwice($this);

    $rice = Merchant::where('name', 'Rice Bowl Station (demo)')->first();
    $row = $rice->hours->first();
    expect($row->break_starts_at)->toStartWith('12:00')->and($row->break_ends_at)->toStartWith('14:00');

    $this->travelTo(CarbonImmutable::parse('2026-11-30 12:30:00', 'Asia/Kuala_Lumpur'));
    $byName = collect($this->getJson('/api/v1/merchants', browseHeaders())->assertOk()->json('data'))->keyBy('name');

    expect($byName['Rice Bowl Station (demo)']['is_open_now'])->toBeFalse() // on break
        ->and($byName['Midnight Bites (demo)']['is_open_now'])->toBeTrue()
        ->and($byName)->not->toHaveKey('Closed Kitchen (demo)');
});

it('has a shop that is closed all of today, at any time of day', function () {
    $now = CarbonImmutable::parse('2026-11-29 12:00:00', 'Asia/Kuala_Lumpur'); // a Sunday
    $this->travelTo($now);
    seedTwice($this);

    $shop = Merchant::where('name', 'Mamak Express (demo)')->first();
    expect($shop->hours->pluck('weekday')->all())->not->toContain($now->dayOfWeekIso)->toHaveCount(6);

    $headers = browseHeaders();
    foreach (['00:00:00', '07:00:00', '12:00:00', '18:00:00', '23:59:59'] as $time) {
        $this->travelTo(CarbonImmutable::parse("2026-11-29 {$time}", 'Asia/Kuala_Lumpur'));
        $row = collect($this->getJson('/api/v1/merchants', $headers)->json('data'))->firstWhere('name', 'Mamak Express (demo)');
        expect($row['is_open_now'])->toBeFalse();
    }
});

it('moves the closed day when re-seeded on another weekday', function () {
    $this->travelTo(CarbonImmutable::parse('2026-11-29 12:00:00', 'Asia/Kuala_Lumpur')); // Sunday
    $this->seed(DatabaseSeeder::class);
    $this->travelTo(CarbonImmutable::parse('2026-12-01 12:00:00', 'Asia/Kuala_Lumpur')); // Tuesday
    $this->seed(DatabaseSeeder::class);

    $days = Merchant::where('name', 'Mamak Express (demo)')->first()->hours->pluck('weekday')->all();

    expect($days)->toBe([1, 3, 4, 5, 6, 7]);
});

it('makes the seeded data visible through the browse API', function () {
    seedTwice($this);
    $headers = browseHeaders();

    expect($this->getJson('/api/v1/merchants', $headers)->json('data'))->toHaveCount(4);
    $foods = $this->getJson('/api/v1/foods?per_page=50', $headers)->json('data');
    expect($foods)->toHaveCount(20 - 1 - 2); // minus the inactive food and the inactive shop's two
    expect($this->getJson('/api/v1/tags/popular', $headers)->json('data'))->toHaveCount(10);
});

it('seeds nothing in production: no test accounts with known passwords, no demo shops', function () {
    config(['studyfuel.admin_demo_password' => 'demo-pass-1234']);
    app()->detectEnvironment(fn () => 'production');

    (new DatabaseSeeder)->run();

    expect(User::count())->toBe(0)->and(Merchant::count())->toBe(0)->and(Food::count())->toBe(0);
});
