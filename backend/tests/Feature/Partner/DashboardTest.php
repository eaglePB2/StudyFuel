<?php

use App\Enums\OrderStatus;
use App\Enums\Role;
use Illuminate\Testing\TestResponse;

const DASH = '/api/v1/partner/dashboard';

beforeEach(function () {
    salesNow();
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
});

function dash(string $range = 'today'): TestResponse
{
    return test()->getJson(DASH.'?range='.$range, test()->headers);
}

it('is for verified merchants with a shop only, on every partner sales route', function (string $path) {
    $this->getJson($path)->assertUnauthorized();
    $this->getJson($path, bearer(userWithRole(Role::Student)))->assertForbidden();
    $this->getJson($path, bearer(userWithRole(Role::Merchant)))->assertForbidden()->assertJsonPath('code', 'forbidden');
    $this->getJson($path, $this->headers)->assertOk();
})->with([DASH.'?range=today', DASH.'/export?range=today', '/api/v1/partner/reviews']);

it('rejects a missing or unknown range', function (?string $range) {
    $this->getJson(DASH.($range === null ? '' : "?range={$range}"), $this->headers)->assertUnprocessable()->assertJsonValidationErrors('range');
})->with([null, 'all', '1d', '', '90d']);

it('rejects an array range', function () {
    $this->getJson(DASH.'?range[]=today', $this->headers)->assertUnprocessable()->assertJsonValidationErrors('range');
});

it('never shows another shop its data', function () {
    $other = mkShop();
    $food = mkFood($other, ['price_sen' => 500]);
    mkSale($other, '2026-12-03 09:00:00', [[$food, 3]]);
    mkRating($food, 5, comment: 'Other shop');

    $data = dash('30d')->assertOk()->json('data');

    expect($data['stats']['orders'])->toBe(['current' => 0, 'previous' => 0])
        ->and($data['top_foods'])->toBe([])->and($data['recent_reviews'])->toBe([])
        ->and($data['rating']['all_time'])->toBe(['average' => null, 'count' => 0]);
});

it('returns the window in the campus zone with an offset', function (string $range, string $from) {
    dash($range)->assertOk()->assertJsonPath('data.range', $range)
        ->assertJsonPath('data.window', ['from' => $from, 'to' => '2026-12-03T14:05:00+08:00']);
})->with([['today', '2026-12-03T00:00:00+08:00'], ['7d', '2026-11-27T00:00:00+08:00'], ['30d', '2026-11-04T00:00:00+08:00']]);

it('counts only sales: paid_at set and a paid-lifecycle status', function () {
    foreach ([OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready, OrderStatus::Collected] as $status) {
        mkSale($this->shop, '2026-12-03 09:00:00', status: $status);
    }
    foreach ([OrderStatus::PendingPayment, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Failed] as $status) {
        mkSale($this->shop, null, status: $status);
        mkSale($this->shop, '2026-12-03 09:00:00', status: $status, attrs: ['paid_at' => '2026-12-03 01:00:00']); // stray paid_at, still not a sale
    }
    mkSale($this->shop, null, status: OrderStatus::Paid, attrs: ['paid_at' => null]);

    dash()->assertOk()->assertJsonPath('data.stats.orders.current', 4)->assertJsonPath('data.stats.revenue_sen.current', 4000);
});

it('closes both ends of the day window: midnight to now, previous is yesterday up to the same time', function () {
    foreach ([ // the label says where each should land: 2 current, 2 previous
        '2026-12-03 00:00:00' => 'current', '2026-12-03 14:05:00' => 'current', '2026-12-03 14:05:01' => 'none', // after now
        '2026-12-02 23:59:59' => 'none', '2026-12-02 14:05:00' => 'previous', '2026-12-02 14:05:01' => 'none', // later than "same time yesterday"
        '2026-12-02 00:00:00' => 'previous', '2026-12-01 23:59:59' => 'none',
    ] as $at => $where) {
        mkSale($this->shop, $at);
    }

    dash()->assertOk()->assertJsonPath('data.stats.orders', ['current' => 2, 'previous' => 2]);
});

it('uses calendar days for 7d and 30d: first local day and previous boundaries', function (string $range, array $inCurrent, array $inPrevious, array $outside) {
    foreach (array_merge($inCurrent, $inPrevious, $outside) as $at) {
        mkSale($this->shop, $at);
    }

    dash($range)->assertOk()->assertJsonPath('data.stats.orders', ['current' => count($inCurrent), 'previous' => count($inPrevious)]);
})->with([
    '7d' => ['7d',
        ['2026-11-27 00:00:00', '2026-12-03 14:05:00'],
        ['2026-11-20 00:00:00', '2026-11-26 14:05:00'],
        ['2026-11-26 23:59:59', '2026-11-26 14:05:01', '2026-11-19 23:59:59', '2026-12-03 14:05:01']],
    '30d' => ['30d',
        ['2026-11-04 00:00:00', '2026-12-03 14:05:00'],
        ['2026-10-05 00:00:00', '2026-11-03 14:05:00'],
        ['2026-11-03 23:59:59', '2026-11-03 14:05:01', '2026-10-04 23:59:59']],
]);

it('sums revenue, orders and items, and rounds the average half up to whole sen', function () {
    $food = mkFood($this->shop, ['price_sen' => 100]);
    $tea = mkFood($this->shop, ['price_sen' => 101]);
    mkSale($this->shop, '2026-12-03 09:00:00', [[$food, 2]]); // 200
    mkSale($this->shop, '2026-12-03 10:00:00', [[$food, 1], [$tea, 1]]); // 201
    mkSale($this->shop, '2026-12-02 09:00:00', [[$tea, 3]]); // previous: 303

    dash()->assertOk()->assertJsonPath('data.stats', [
        'revenue_sen' => ['current' => 401, 'previous' => 303],
        'orders' => ['current' => 2, 'previous' => 1],
        'items_sold' => ['current' => 4, 'previous' => 3],
        'average_order_sen' => ['current' => 201, 'previous' => 303], // 200.5 -> 201
    ]);
});

it('has null averages and zeros when nothing was sold', function () {
    dash('30d')->assertOk()
        ->assertJsonPath('data.stats.average_order_sen', ['current' => null, 'previous' => null])
        ->assertJsonPath('data.stats.revenue_sen', ['current' => 0, 'previous' => 0])
        ->assertJsonPath('data.stats.items_sold', ['current' => 0, 'previous' => 0])
        ->assertJsonPath('data.by_hour', array_fill(0, 24, 0))
        ->assertJsonPath('data.top_foods', []);
});

it('returns 24 zero-filled hourly points for today, including hours to come', function () {
    mkSale($this->shop, '2026-12-03 09:10:00', attrs: ['total_sen' => 700]);
    mkSale($this->shop, '2026-12-03 09:50:00', attrs: ['total_sen' => 300]);
    mkSale($this->shop, '2026-12-03 00:00:00', attrs: ['total_sen' => 100]);

    $series = dash()->assertOk()->json('data.series');

    expect($series['unit'])->toBe('hour')->and($series['points'])->toHaveCount(24)
        ->and($series['points'][0])->toBe(['start' => '2026-12-03T00:00:00+08:00', 'orders' => 1, 'revenue_sen' => 100])
        ->and($series['points'][9])->toBe(['start' => '2026-12-03T09:00:00+08:00', 'orders' => 2, 'revenue_sen' => 1000])
        ->and($series['points'][23])->toBe(['start' => '2026-12-03T23:00:00+08:00', 'orders' => 0, 'revenue_sen' => 0])
        ->and(array_sum(array_column($series['points'], 'orders')))->toBe(3);
});

it('returns every day for 7d and 30d, oldest first, with the local day deciding the bucket', function (string $range, int $count, string $first) {
    mkSale($this->shop, '2026-12-03 00:00:01', attrs: ['total_sen' => 500]);
    mkSale($this->shop, '2026-12-02 23:59:59', attrs: ['total_sen' => 250]); // 15:59 UTC the day before the UTC date changes: still 12-02 local
    mkSale($this->shop, '2026-12-02 07:00:00', attrs: ['total_sen' => 50]); // 23:00 UTC on 12-01

    $series = dash($range)->assertOk()->json('data.series');
    $points = $series['points'];

    expect($series['unit'])->toBe('day')->and($points)->toHaveCount($count)
        ->and($points[0]['start'])->toBe($first)->and($points[$count - 1])->toBe(['start' => '2026-12-03T00:00:00+08:00', 'orders' => 1, 'revenue_sen' => 500])
        ->and($points[$count - 2])->toBe(['start' => '2026-12-02T00:00:00+08:00', 'orders' => 2, 'revenue_sen' => 300])
        ->and($points[$count - 3]['orders'])->toBe(0);
})->with([['7d', 7, '2026-11-27T00:00:00+08:00'], ['30d', 30, '2026-11-04T00:00:00+08:00']]);

it('counts orders per local hour of day over the window', function () {
    mkSale($this->shop, '2026-12-03 12:30:00');
    mkSale($this->shop, '2026-12-02 12:45:00');
    mkSale($this->shop, '2026-12-02 00:00:00'); // midnight local is 16:00 UTC the day before
    mkSale($this->shop, '2026-12-02 23:59:59');
    mkSale($this->shop, '2026-11-20 08:00:00'); // outside 7d

    $hours = dash('7d')->assertOk()->json('data.by_hour');

    expect($hours)->toHaveCount(24)->and($hours[12])->toBe(2)->and($hours[0])->toBe(1)->and($hours[23])->toBe(1)->and($hours[8])->toBe(0)->and(array_sum($hours))->toBe(4);
});

it('ranks top foods by quantity, revenue, name, caps at 5 and groups by food', function () {
    $mk = fn (string $name, int $price) => mkFood($this->shop, ['name' => $name, 'price_sen' => $price]);
    $a = $mk('Alpha', 500);
    $b = $mk('Bravo', 500);
    $c = $mk('Charlie', 900);
    $d = $mk('Delta', 100);
    $e = $mk('Echo', 100);
    $f = $mk('Foxtrot', 100);
    $g = $mk('Golf', 100);
    mkSale($this->shop, '2026-12-03 09:00:00', [[$c, 5], [$a, 2], [$b, 2]]);
    mkSale($this->shop, '2026-12-03 10:00:00', [[$a, 1]]); // Alpha: 3 across two orders, 1500
    mkSale($this->shop, '2026-12-03 11:00:00', [[$b, 3]]); // Bravo: 5 qty, 2500
    mkSale($this->shop, '2026-12-03 12:00:00', [[$d, 1], [$e, 1], [$f, 1], [$g, 1]]);
    mkSale($this->shop, '2026-12-02 09:00:00', [[$g, 99]]); // previous window: not counted
    mkSale($this->shop, null, [[$g, 99]], OrderStatus::PendingPayment);

    $names = array_column(dash()->assertOk()->json('data.top_foods'), 'name');

    // Charlie 5 qty/4500, Bravo 5/2500 (revenue breaks the tie), Alpha 3, then qty-1 foods by name; Echo/Foxtrot/Golf are cut
    expect($names)->toBe(['Charlie', 'Bravo', 'Alpha', 'Delta', 'Echo']);
    $top = dash()->json('data.top_foods');
    expect($top[2])->toBe(['food_id' => $a->id, 'name' => 'Alpha', 'quantity' => 3, 'revenue_sen' => 1500, 'is_deleted' => false]);
});

it('breaks a full quantity and revenue tie by name', function () {
    $z = mkFood($this->shop, ['name' => 'Zed', 'price_sen' => 100]);
    $y = mkFood($this->shop, ['name' => 'Yak', 'price_sen' => 100]);
    mkSale($this->shop, '2026-12-03 09:00:00', [[$z, 1], [$y, 1]]);

    expect(array_column(dash()->json('data.top_foods'), 'name'))->toBe(['Yak', 'Zed']);
});

it('still counts soft-deleted foods, under their current name, flagged is_deleted', function () {
    $gone = mkFood($this->shop, ['name' => 'Retired Curry', 'price_sen' => 400]);
    mkSale($this->shop, '2026-12-03 09:00:00', [[$gone, 2]]);
    $gone->delete();

    dash()->assertOk()->assertJsonPath('data.stats.revenue_sen.current', 800)
        ->assertJsonPath('data.top_foods', [['food_id' => $gone->id, 'name' => 'Retired Curry', 'quantity' => 2, 'revenue_sen' => 800, 'is_deleted' => true]]);
});

it('splits ratings into range, previous and all time, rounded to 1 decimal, hidden ones excluded', function () {
    $food = mkFood($this->shop);
    $gone = mkFood($this->shop);
    mkRating($food, 5, '2026-12-03 09:00:00');
    mkRating($food, 4, '2026-12-03 00:00:00');
    mkRating($gone, 4, '2026-12-02 09:00:00'); // today? no: 12-02, so previous for 'today'
    $gone->delete(); // a trashed food's ratings still belong to the shop
    mkRating($food, 1, '2026-12-03 09:00:00', attrs: ['hidden_at' => now()]);
    mkRating($food, 2, '2026-12-02 14:05:01'); // after the previous window ends
    mkRating($food, 3, '2026-11-01 09:00:00');
    mkRating(mkFood(mkShop()), 1, '2026-12-03 09:00:00'); // another shop

    dash()->assertOk()->assertJsonPath('data.rating', [
        'range' => ['average' => 4.5, 'count' => 2, 'previous_average' => 4, 'previous_count' => 1],
        'all_time' => ['average' => 3.6, 'count' => 5], // (5+4+4+2+3)/5 = 3.6
    ]);
});

it('rounds the rating average to one decimal and gives null for no ratings', function () {
    $food = mkFood($this->shop);
    foreach ([4, 4, 5] as $stars) {
        mkRating($food, $stars);
    }

    dash()->assertOk()->assertJsonPath('data.rating.range.average', 4.3)->assertJsonPath('data.rating.range.previous_average', null)
        ->assertJsonPath('data.rating.range.previous_count', 0)->assertJsonPath('data.rating.all_time.average', 4.3);
});

it('lists the 3 newest visible reviews whatever the range', function () {
    $food = mkFood($this->shop);
    foreach (['2026-09-01', '2026-09-02', '2026-09-03', '2026-09-04'] as $i => $day) {
        mkRating($food, 5, "{$day} 10:00:00", "Comment {$i}");
    }
    mkRating($food, 5, '2026-09-05 10:00:00', attrs: ['hidden_at' => now()]);

    $reviews = dash('today')->assertOk()->json('data.recent_reviews');

    expect(array_column($reviews, 'comment'))->toBe(['Comment 3', 'Comment 2', 'Comment 1'])
        ->and(array_keys($reviews[0]))->toBe(['id', 'stars', 'comment', 'reviewer', 'food_name', 'hidden', 'updated_at']);
});
