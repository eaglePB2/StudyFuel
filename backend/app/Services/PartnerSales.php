<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Http\Resources\PartnerReviewResource;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\Order;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Query\Builder as QueryBuilder;
use Illuminate\Support\Facades\DB;

/**
 * Sales numbers of one shop for `today`, `7d` or `30d` (docs/api/partner-dashboard-v1.md).
 * Every window is closed on both ends, [from, to] in whole seconds; the previous window is the current one shifted back whole calendar days.
 * Orders are bucketed in SQL: paid_at is stored in UTC, so it is converted to the campus zone first.
 */
class PartnerSales
{
    private const DAYS = ['today' => 1, '7d' => 7, '30d' => 30];

    private const LOCAL = "orders.paid_at AT TIME ZONE 'UTC' AT TIME ZONE ?";

    public readonly string $zone;

    /** @var array{CarbonImmutable, CarbonImmutable} */
    private array $current;

    /** @var array{CarbonImmutable, CarbonImmutable} */
    private array $previous;

    public function __construct(private readonly Merchant $shop, public readonly string $range)
    {
        $this->zone = config('studyfuel.timezone');
        $days = self::DAYS[$range];
        $now = CarbonImmutable::now($this->zone)->startOfSecond();
        $from = $now->startOfDay()->subDays($days - 1);
        $this->current = [$from, $now];
        $this->previous = [$from->subDays($days), $now->subDays($days)];
    }

    /** @return array<string, mixed> */
    public function dashboard(): array
    {
        [$from, $to] = $this->current;
        $unit = $this->range === 'today' ? 'hour' : 'day';

        return [
            'range' => $this->range,
            'window' => ['from' => $from->toIso8601String(), 'to' => $to->toIso8601String()],
            'stats' => $this->stats(),
            'series' => ['unit' => $unit, 'points' => $this->series($unit)],
            'by_hour' => $this->byHour(),
            'top_foods' => $this->topFoods(),
            'rating' => $this->rating(),
            'recent_reviews' => PartnerReviewResource::collection($this->reviews(withHidden: false)->limit(3)->get())->resolve(),
        ];
    }

    /** Orders of the current window with lines and customer, in CSV order. @return Builder<Order> */
    public function exportOrders(): Builder
    {
        return Order::query()->where('merchant_id', $this->shop->id)
            ->whereNotNull('paid_at')->whereIn('status', OrderStatus::chain())
            ->whereBetween('paid_at', $this->utc($this->current))
            ->with('user:id,name', 'items')->orderBy('paid_at')->orderBy('id');
    }

    /** The shop's ratings, hidden ones included (shown to the stall as hidden), newest first; equal `updated_at` falls back to the higher id first. @return Builder<FoodRating> */
    public function reviews(bool $withHidden = true): Builder
    {
        return $this->ratingsOf($withHidden)->with('user:id,name', 'food:id,name')->orderByDesc('updated_at')->orderByDesc('id');
    }

    /** @return array<string, mixed> */
    private function rating(): array
    {
        $now = $this->ratings($this->current);
        $before = $this->ratings($this->previous);

        return [
            'range' => $now + ['previous_average' => $before['average'], 'previous_count' => $before['count']],
            'all_time' => $this->ratings(null),
        ];
    }

    /** @return array<string, array{current: int|null, previous: int|null}> */
    private function stats(): array
    {
        $current = $this->totals($this->current);
        $previous = $this->totals($this->previous);
        $stats = [];
        foreach (['revenue_sen', 'orders', 'items_sold', 'average_order_sen'] as $key) {
            $stats[$key] = ['current' => $current[$key], 'previous' => $previous[$key]];
        }

        return $stats;
    }

    /** @param array{CarbonImmutable, CarbonImmutable} $window */
    private function totals(array $window): array
    {
        $row = $this->sales($window)->selectRaw('count(*) as orders, coalesce(sum(orders.total_sen), 0) as revenue')->first();
        $orders = (int) $row->orders;
        $revenue = (int) $row->revenue;

        return [
            'revenue_sen' => $revenue,
            'orders' => $orders,
            'items_sold' => (int) $this->sales($window)->join('order_items', 'order_items.order_id', '=', 'orders.id')->sum('order_items.quantity'),
            'average_order_sen' => $orders === 0 ? null : intdiv(2 * $revenue + $orders, 2 * $orders), // half up, integers only
        ];
    }

    /** Every bucket of the window, zero-filled, oldest first. @return list<array<string, mixed>> */
    private function series(string $unit): array
    {
        [$from] = $this->current;
        $rows = $this->sales($this->current)
            ->selectRaw('date_trunc(?, '.self::LOCAL.') as bucket, count(*) as orders, sum(orders.total_sen) as revenue', [$unit, $this->zone])
            ->groupBy('bucket')->get()->keyBy('bucket');

        $count = $unit === 'hour' ? 24 : self::DAYS[$this->range];
        $points = [];
        for ($i = 0; $i < $count; $i++) {
            $start = $unit === 'hour' ? $from->addHours($i) : $from->addDays($i);
            $row = $rows->get($start->format('Y-m-d H:i:s'));
            $points[] = ['start' => $start->toIso8601String(), 'orders' => (int) ($row->orders ?? 0), 'revenue_sen' => (int) ($row->revenue ?? 0)];
        }

        return $points;
    }

    /** @return list<int> */
    private function byHour(): array
    {
        $rows = $this->sales($this->current)
            ->selectRaw('extract(hour from '.self::LOCAL.')::int as hour, count(*) as orders', [$this->zone])
            ->groupBy('hour')->pluck('orders', 'hour');

        return array_map(fn (int $h) => (int) ($rows[$h] ?? 0), range(0, 23));
    }

    /** @return list<array<string, mixed>> */
    private function topFoods(): array
    {
        return $this->sales($this->current)
            ->join('order_items', 'order_items.order_id', '=', 'orders.id')
            ->join('foods', 'foods.id', '=', 'order_items.food_id') // trashed foods stay joined
            ->groupBy('foods.id', 'foods.name', 'foods.deleted_at')
            ->selectRaw('foods.id as food_id, foods.name, foods.deleted_at, sum(order_items.quantity) as quantity, sum(order_items.line_total_sen) as revenue')
            ->orderByRaw('sum(order_items.quantity) desc, sum(order_items.line_total_sen) desc')->orderBy('foods.name')->orderBy('foods.id')
            ->limit(5)->get()
            ->map(fn ($r) => [
                'food_id' => (int) $r->food_id, 'name' => $r->name, 'quantity' => (int) $r->quantity,
                'revenue_sen' => (int) $r->revenue, 'is_deleted' => $r->deleted_at !== null,
            ])->all();
    }

    /**
     * @param  array{CarbonImmutable, CarbonImmutable}|null  $window  null = all time
     * @return array{average: float|null, count: int}
     */
    private function ratings(?array $window): array
    {
        $query = $this->ratingsOf();
        if ($window !== null) {
            $query->whereBetween('created_at', $this->utc($window));
        }
        $row = $query->toBase()->selectRaw('count(*) as count, sum(stars) as total')->first();
        $count = (int) $row->count;

        return ['average' => $count === 0 ? null : round($row->total / $count, 1), 'count' => $count];
    }

    /** Ratings of this shop's foods, trashed ones included; hidden ones only when asked (never for counting). @return Builder<FoodRating> */
    private function ratingsOf(bool $withHidden = false): Builder
    {
        return FoodRating::query()->when(! $withHidden, fn ($q) => $q->whereNull('hidden_at'))
            ->whereIn('food_id', Food::withTrashed()->where('merchant_id', $this->shop->id)->select('id'));
    }

    /** Sales of the window: paid at some point and still on the paid lifecycle. @param array{CarbonImmutable, CarbonImmutable} $window */
    private function sales(array $window): QueryBuilder
    {
        return DB::table('orders')->where('orders.merchant_id', $this->shop->id)
            ->whereNotNull('orders.paid_at')->whereIn('orders.status', array_column(OrderStatus::chain(), 'value'))
            ->whereBetween('orders.paid_at', $this->utc($window));
    }

    /** @param array{CarbonImmutable, CarbonImmutable} $window @return array{string, string} */
    private function utc(array $window): array
    {
        return array_map(fn (CarbonImmutable $t) => $t->utc()->format('Y-m-d H:i:s'), $window);
    }
}
