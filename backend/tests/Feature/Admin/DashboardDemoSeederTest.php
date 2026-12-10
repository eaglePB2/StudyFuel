<?php

use App\Enums\OrderStatus;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Services\PlatformSales;
use Database\Seeders\DashboardDemoSeeder;

beforeEach(fn () => salesNow());

function demoShopFigures(): array
{
    return Merchant::query()->where('name', 'like', '%(demo)')->orderBy('name')->get()
        ->mapWithKeys(fn ($m) => [$m->name => [Order::where('merchant_id', $m->id)->count(), (int) Order::where('merchant_id', $m->id)->sum('total_sen')]])->all();
}

it('seeds five fictional shops with about 100 days of orders, a few refunded, and the dashboard reads them', function () {
    $this->seed(DashboardDemoSeeder::class);
    $figures = demoShopFigures();

    expect($figures)->toHaveCount(5)->and($figures['Quiet Corner (demo)'][0])->toBe(0)
        ->and($figures['Noodle House (demo)'][0])->toBeGreaterThan(300);
    expect(Order::where('status', OrderStatus::Refunded)->count())->toBeGreaterThan(0)
        ->and(Order::where('status', OrderStatus::Refunded)->whereColumn('refunded_at', '<', 'paid_at')->count())->toBe(0);

    $old = Merchant::where('name', 'Old Kitchen (demo)')->firstOrFail();
    expect($old->is_active)->toBeFalse()->and(Order::where('merchant_id', $old->id)->where('paid_at', '>', now()->subDays(54))->count())->toBe(0);

    $quiet = (new PlatformSales('90d'))->stalls()->where('merchants.name', 'Quiet Corner (demo)')->firstOrFail();
    expect($quiet->orders_count)->toBe(0)->and((new PlatformSales('90d'))->headline()['current']['stalls'])->toBe(4)->and((new PlatformSales('30d'))->headline()['current']['stalls'])->toBe(3); // the hidden shop sold 55 to 99 days ago
});

it('is idempotent: a second run leaves the same shops, foods and orders', function () {
    $this->seed(DashboardDemoSeeder::class);
    $first = [demoShopFigures(), Merchant::count(), Food::count(), User::count()];
    $this->seed(DashboardDemoSeeder::class);

    expect([demoShopFigures(), Merchant::count(), Food::count(), User::count()])->toBe($first);
});

it('refuses to run outside local and testing, and is not part of DatabaseSeeder', function () {
    app()->detectEnvironment(fn () => 'production');

    expect(fn () => (new DashboardDemoSeeder)->run())->toThrow(RuntimeException::class, 'only runs when APP_ENV is local or testing')
        ->and(file_get_contents(database_path('seeders/DatabaseSeeder.php')))->not->toContain('DashboardDemoSeeder');
});

it('does not reseed the global random generator', function () {
    mt_srand(42);
    $expected = [mt_rand(), mt_rand()];

    mt_srand(42);
    $this->seed(DashboardDemoSeeder::class);

    expect([mt_rand(), mt_rand()])->toBe($expected);
});
