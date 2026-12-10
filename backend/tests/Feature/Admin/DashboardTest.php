<?php

use App\Enums\OrderStatus;
use App\Filament\Pages\Dashboard;
use App\Filament\Widgets\HeadlineCards;
use App\Filament\Widgets\SalesChart;
use App\Filament\Widgets\StallsTable;
use App\Models\AdminAuditLog;
use App\Models\Merchant;
use App\Models\User;
use App\Services\PlatformSales;
use App\Support\Csv;
use Carbon\CarbonImmutable;
use Filament\Actions\Testing\TestAction;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;

/** Campus-local time as the UTC value the database stores. */
function utcAt(string $local): CarbonImmutable
{
    return CarbonImmutable::parse($local, 'Asia/Kuala_Lumpur')->utc();
}

/**
 * Orders around "now" = Thu 2026-12-03 14:05 campus time (salesNow). Shops: A and C listed, B and D hidden; A and B sell, C idles, D has nothing.
 * Every sale is RM10 unless noted, each by a new student unless a name says otherwise.
 *
 * @return array{a: Merchant, b: Merchant, c: Merchant, d: Merchant}
 */
function platformData(): array
{
    salesNow();
    [$a, $c] = [mkShop(['name' => 'Alpha Stall (demo)']), mkShop(['name' => 'Charlie Stall (demo)'])];
    [$b, $d] = [mkShop(['name' => 'Bravo Stall (demo)', 'is_active' => false]), mkShop(['name' => 'Delta Stall (demo)', 'is_active' => false])];
    [$s1, $s2, $s3, $s4, $s5, $s6] = User::factory()->count(6)->create()->all();
    $twenty = fn ($shop) => [[mkFood($shop, ['price_sen' => 1000]), 2]];

    // 7 days (27 Nov to now): 5 sales, RM60, students s1 s2 s3, stalls A B
    mkSale($a, '2026-12-03 09:00:00', user: $s1);
    mkSale($a, '2026-12-02 13:00:00', $twenty($a), user: $s2);   // inside yesterday's "same time of day"
    mkSale($a, '2026-12-02 14:06:00', user: $s1);                // after it
    mkSale($a, '2026-11-27 00:00:00', user: $s1);                // first second of the 7-day window
    mkSale($b, '2026-11-30 10:00:00', user: $s3);
    // previous 7 days (20 to 26 Nov 14:05): 2 sales, RM20, students s1 s4, stall A
    mkSale($a, '2026-11-26 13:00:00', user: $s1);
    mkSale($a, '2026-11-22 10:00:00', user: $s4);
    mkSale($a, '2026-11-26 23:59:59');                           // in neither 7-day window
    // older
    mkSale($a, '2026-11-10 10:00:00', user: $s5);                // 30 days
    mkSale($b, '2026-10-10 10:00:00', user: $s6);                // 90 days; the 30-day window's previous
    // never counted as sales
    foreach ([OrderStatus::PendingPayment, OrderStatus::Failed, OrderStatus::Expired, OrderStatus::Cancelled] as $status) {
        mkSale($a, '2026-12-03 10:00:00', status: $status);
    }
    mkSale($a, '2026-12-03 14:05:01');                           // the future
    // refunds: counted by refunded_at, never as sales
    mkSale($b, '2026-11-29 10:00:00', status: OrderStatus::Refunded, attrs: ['refunded_at' => utcAt('2026-12-02 10:00:00')]);
    mkSale($a, '2026-12-02 11:00:00', status: OrderStatus::Refunded, attrs: ['refunded_at' => utcAt('2026-12-03 10:00:00')]);

    return compact('a', 'b', 'c', 'd');
}

it('computes every headline figure of each window with its previous window', function (string $range, array $now, array $before) {
    platformData();
    $keys = ['sales_sen', 'orders', 'average_order_sen', 'students', 'stalls', 'refunds', 'refund_sen'];
    $h = (new PlatformSales($range))->headline();

    expect($h['current'])->toBe(array_combine($keys, $now))->and($h['previous'])->toBe(array_combine($keys, $before))->and($h['listed'])->toBe(2);
})->with([
    'today' => ['today', [1000, 1, 1000, 1, 1, 1, 1000], [2000, 1, 2000, 1, 1, 1, 1000]],
    '7d' => ['7d', [6000, 5, 1200, 3, 2, 2, 2000], [2000, 2, 1000, 2, 1, 0, 0]],
    '30d' => ['30d', [10000, 9, 1111, 6, 2, 2, 2000], [1000, 1, 1000, 1, 1, 0, 0]],
    '90d' => ['90d', [11000, 10, 1100, 7, 2, 2, 2000], [0, 0, 0, 0, 0, 0, 0]],
]);

it('falls back to 7 days for an unknown or missing window', function (?string $range) {
    salesNow();

    expect((new PlatformSales($range))->range)->toBe('7d');
})->with(['bogus', '', null, '1y', '7D']);

it('words the change against the previous window and never divides by zero', function () {
    salesNow();
    $week = new PlatformSales('7d');

    expect($week->compare(12, 10, 'orders'))->toBe(['trend' => 'up', 'text' => '+20% vs previous 7 days'])
        ->and($week->compare(1, 4, 'orders'))->toBe(['trend' => 'down', 'text' => '-75% vs previous 7 days'])
        ->and($week->compare(5, 5, 'orders'))->toBe(['trend' => 'flat', 'text' => 'No change vs previous 7 days'])
        ->and($week->compare(5, 0, 'sales'))->toBe(['trend' => 'none', 'text' => 'No sales in the previous 7 days'])
        ->and($week->compare(0, 0, 'refunds'))->toBe(['trend' => 'none', 'text' => 'No refunds in the previous 7 days'])
        ->and((new PlatformSales('today'))->compare(1, 2, 'sales'))->toBe(['trend' => 'down', 'text' => '-50% vs yesterday'])
        ->and((new PlatformSales('today'))->compare(1, 0, 'sales'))->toBe(['trend' => 'none', 'text' => 'No sales yesterday']);
});

it('compares Today with yesterday up to the same time of day, not the full yesterday', function () {
    platformData();
    $h = (new PlatformSales('today'))->headline();

    expect($h['previous']['sales_sen'])->toBe(2000)->and($h['previous']['orders'])->toBe(1); // the 14:06 sale of yesterday stays out
});

it('puts a sale at 23:30 campus time on its campus day and inside the right window', function () {
    salesNow();
    $shop = mkShop();
    mkSale($shop, '2026-12-02 23:30:00');   // 15:30 UTC on the 2nd
    mkSale($shop, '2026-12-03 00:30:00');   // 16:30 UTC on the 2nd, but campus day the 3rd

    $today = new PlatformSales('today');
    $days = collect((new PlatformSales('7d'))->series())->mapWithKeys(fn ($p) => [$p['start']->format('Y-m-d') => $p['orders']]);

    expect($today->headline()['current']['orders'])->toBe(1)->and($today->headline()['previous']['orders'])->toBe(0) // 23:30 is after yesterday's 14:05
        ->and($days['2026-12-02'])->toBe(1)->and($days['2026-12-03'])->toBe(1)
        ->and(collect($today->series())->first())->toMatchArray(['orders' => 1]); // the 00:00 hour
});

it('zero-fills chart buckets: hourly for Today, daily for the other windows', function () {
    platformData();

    $today = (new PlatformSales('today'))->series();
    expect($today)->toHaveCount(15) // 00:00 to 14:00
        ->and($today[0]['start']->format('H:i'))->toBe('00:00')->and($today[9]['sales_sen'])->toBe(1000)
        ->and(array_sum(array_column($today, 'sales_sen')))->toBe(1000);

    $week = (new PlatformSales('7d'))->series();
    expect(array_map(fn ($p) => $p['start']->format('j M'), $week))->toBe(['27 Nov', '28 Nov', '29 Nov', '30 Nov', '1 Dec', '2 Dec', '3 Dec'])
        ->and(array_column($week, 'sales_sen'))->toBe([1000, 0, 0, 1000, 0, 3000, 1000])
        ->and(array_column($week, 'orders'))->toBe([1, 0, 0, 1, 0, 2, 1]);

    expect((new PlatformSales('30d'))->series())->toHaveCount(30)->and((new PlatformSales('90d'))->series())->toHaveCount(90);
});

it('lists listed shops and shops with a sale or refund, with grouped figures, best seller first', function () {
    ['a' => $a, 'b' => $b, 'c' => $c, 'd' => $d] = platformData();

    $rows = (new PlatformSales('7d'))->stalls()->orderByDesc('sales_sen')->orderBy('merchants.name')->get();

    expect($rows->pluck('id')->all())->toBe([$a->id, $b->id, $c->id]) // D: hidden, nothing in the window
        ->and($rows->map(fn ($r) => [$r->orders_count, $r->sales_sen, $r->refunds_count, $r->refund_sen])->all())
        ->toBe([[4, 5000, 1, 1000], [1, 1000, 1, 1000], [0, 0, 0, 0]]);
});

it('shows a hidden shop that had a sale in the window with its status', function () {
    ['b' => $b] = platformData();
    $row = (new PlatformSales('7d'))->stalls()->whereKey($b->id)->firstOrFail();

    expect(StallsTable::status($row))->toBe('Hidden by admin');
});

it('names the status like the Shops screen, and Paused for a listed shop that is paused', function () {
    $listed = mkShop();
    $paused = mkShop(['paused_at' => now()->subHour()]);
    $hidden = mkShop(['is_active' => false]);
    $gone = mkShop(['is_active' => false]);
    $gone->user->forceFill(['deactivated_at' => now()])->save();

    expect(array_map(fn ($s) => StallsTable::status($s->load('user')), [$listed, $paused, $hidden, $gone]))
        ->toBe(['Listed', 'Paused', 'Hidden by admin', 'Partner deactivated']);
});

it('shows the table with shares, zero rows and the rating placeholder, and sorts by any number column', function () {
    platformData();

    Livewire::test(StallsTable::class, ['window' => '7d'])
        ->assertSeeInOrder(['Alpha Stall (demo)', 'Listed', 'RM 50.00', '83.3%', 'Bravo Stall (demo)', 'Hidden by admin', 'RM 10.00', '16.7%', 'Charlie Stall (demo)', 'RM 0.00', '0.0%'])
        ->assertDontSee('Delta Stall (demo)')
        ->sortTable('sales_sen', 'asc')->assertSeeInOrder(['Charlie Stall', 'Bravo Stall', 'Alpha Stall'])
        ->sortTable('orders_count', 'desc')->assertSeeInOrder(['Alpha Stall', 'Bravo Stall', 'Charlie Stall'])
        ->sortTable('average', 'desc')->assertSeeInOrder(['Alpha Stall', 'Bravo Stall', 'Charlie Stall'])
        ->sortTable('refunds_count', 'asc')->assertSeeInOrder(['Charlie Stall', 'Alpha Stall', 'Bravo Stall'])
        ->sortTable('rating_average', 'desc')->assertSuccessful();
});

it('links each shop to the Shops screen', function () {
    platformData();

    Livewire::test(StallsTable::class, ['window' => '7d'])->assertSeeHtml('/admin/shops?tableSearch=Alpha%20Stall%20%28demo%29');
});

it('shows 0 for every shop on an empty platform and says there are no sales', function () {
    salesNow();
    mkShop(['name' => 'Echo Stall (demo)']);

    Livewire::test(StallsTable::class, ['window' => '7d'])->assertSee('Echo Stall (demo)')->assertSee('0 (RM 0.00)');
    Livewire::test(SalesChart::class, ['window' => '7d'])->assertSee('No sales in this period yet');
    Livewire::test(HeadlineCards::class, ['window' => '7d'])->assertSee('RM 0.00')->assertSee('No sales in the previous 7 days');
});

it('renders the cards with the change text', function () {
    platformData();

    Livewire::test(HeadlineCards::class, ['window' => '7d'])
        ->assertSee('RM 60.00')->assertSee('+200% vs previous 7 days')->assertSee('RM 12.00')->assertSee('+20% vs previous 7 days')
        ->assertSee('Active stalls (of 2 listed)')->assertSee('No refunds in the previous 7 days')->assertSee('2 (RM 20.00)')
        ->assertSeeHtml('<svg'); // the arrow icon beside the text
    Livewire::test(HeadlineCards::class, ['window' => 'today'])->assertSee('-50% vs yesterday')->assertSeeHtml('<svg');
});

it('gives the chart a text summary with the total and the peak', function () {
    platformData();

    Livewire::test(SalesChart::class, ['window' => '7d'])
        ->assertSee('Sales over the last 7 days: RM 60.00 total, highest on Wednesday 2 Dec at RM 30.00')
        ->assertDontSee('No sales in this period yet');
    Livewire::test(SalesChart::class, ['window' => 'today'])->assertSee('Sales over today: RM 10.00 total, highest at 09:00 at RM 10.00');
});

it('exports the table as CSV named after the window and the date, with an audit entry', function () {
    platformData();
    actingAsAdmin(mkAdmin());

    $expected = function () {
        ob_start();
        Csv::download('x.csv', ['Shop', 'Status', 'Orders', 'Sales (RM)', 'Average order (RM)', 'Share of sales', 'Refunds', 'Refunds (RM)', 'Rating'], [
            ['Alpha Stall (demo)', 'Listed', 4, '50.00', '12.50', '83.3%', 1, '10.00', null],
            ['Bravo Stall (demo)', 'Hidden by admin', 1, '10.00', '10.00', '16.7%', 1, '10.00', null],
            ['Charlie Stall (demo)', 'Listed', 0, '0.00', '0.00', '0.0%', 0, '0.00', null],
        ])->sendContent();

        return ob_get_clean();
    };

    Livewire::test(StallsTable::class, ['window' => '7d'])->callAction(TestAction::make('export')->table())
        ->assertFileDownloaded('studyfuel-sales-7d-2026-12-03.csv', $expected());

    expect(AdminAuditLog::where('action', 'export.dashboard')->firstOrFail()->changes)->toBe(['rows' => [null, 3]]);
});

it('opens for every admin and nobody else, with the window kept in the URL', function (string $who, bool $allowed) {
    platformData();
    $user = match ($who) {
        'admin' => mkAdmin(),
        'super admin' => mkAdmin(true),
        'student' => User::factory()->create(),
        'partner' => mkShop()->user,
    };

    $res = $this->actingAs($user)->get('/admin?window=30d')->assertStatus($allowed ? 200 : 403);
    $allowed && $res->assertSee('Dashboard')->assertSee('Sales window')->assertSee('RM 90.00')->assertSee('Sales by stall');
})->with([['admin', true], ['super admin', true], ['student', false], ['partner', false]]);

it('sends a guest to the login page', function () {
    $this->get('/admin')->assertRedirect('/admin/login');
});

it('passes the window to the widgets, falling back to 7 days when it is unknown', function () {
    actingAsAdmin(mkAdmin());

    Livewire::test(Dashboard::class)->assertSet('window', '7d')->assertOk();
    Livewire::withQueryParams(['window' => 'bogus'])->test(Dashboard::class)->assertSet('window', 'bogus')->assertSee('7 days');
    expect(Livewire::withQueryParams(['window' => '90d'])->test(Dashboard::class)->instance()->getWidgetData())->toBe(['window' => '90d'])
        ->and(Livewire::withQueryParams(['window' => 'bogus'])->test(Dashboard::class)->instance()->getWidgetData())->toBe(['window' => '7d']);
    Livewire::test(Dashboard::class)->call('$set', 'window', 'today')->assertSet('window', 'today');
});

it('runs the same number of queries whatever the number of shops', function () {
    ['a' => $a] = platformData();
    $this->freezeSecond(); // before any request: Sanctum-style writes on a second change made the AF-P3 counts flaky
    $admin = mkAdmin();

    $queries = function () use ($admin) {
        DB::flushQueryLog();
        DB::enableQueryLog();
        $this->actingAs($admin)->get('/admin')->assertOk();

        return count(DB::getQueryLog());
    };
    $this->actingAs($admin)->get('/admin'); // warm up: first request may write the session
    $before = $queries();

    foreach (range(1, 6) as $i) {
        $shop = mkShop(['is_active' => $i % 2 === 0]);
        mkSale($shop, '2026-12-03 10:00:00');
        mkSale($shop, '2026-12-02 10:00:00', status: OrderStatus::Refunded, attrs: ['refunded_at' => utcAt('2026-12-03 09:00:00')]);
    }

    expect($queries())->toBe($before);
});

it('never packs more than three headline cards in a row, so values are not clipped beside the sidebar', function () {
    $columns = (fn () => $this->getColumns())->call(new HeadlineCards);

    expect(max($columns))->toBeLessThanOrEqual(3);
});

it('puts every chart dataset on a declared axis and uses the default y, which Chart.js always draws', function () {
    $chart = new SalesChart;
    $ids = array_column((fn () => $this->getData())->call($chart)['datasets'], 'yAxisID');
    $scales = array_keys((fn () => $this->getOptions())->call($chart)['scales']);

    expect($scales)->toEqualCanonicalizing($ids)->and($ids)->toContain('y');
});

it('pins the AF-P4 dashboard indexes: partial paid_at and plain refunded_at', function () {
    $indexes = collect(DB::select("select indexname, indexdef from pg_indexes where tablename = 'orders'"))->pluck('indexdef', 'indexname');

    expect($indexes['orders_paid_at_index'])->toContain('(paid_at)')->toContain('WHERE (paid_at IS NOT NULL)')
        ->and($indexes['orders_refunded_at_index'])->toContain('(refunded_at)');
});

it('keeps the Dashboard as the first navigation item, outside any group, and as the panel home', function () {
    $this->actingAs(mkAdmin());
    Filament\Facades\Filament::setCurrentPanel('admin');

    $first = collect(Filament\Facades\Filament::getNavigation())->first();

    expect($first->getLabel())->toBeNull()->and($first->getItems()->first()->getLabel())->toBe('Dashboard')
        ->and(Dashboard::getNavigationSort())->toBeLessThan(0)
        ->and(Filament\Facades\Filament::getPanel('admin')->getPath())->toBe('admin');
    $this->get('/admin')->assertOk()->assertSee('Dashboard');
});
