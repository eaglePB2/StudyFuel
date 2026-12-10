<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Models\Merchant;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Query\Builder as QueryBuilder;
use Illuminate\Support\Facades\DB;

/**
 * Platform-wide sales for the admin dashboard (docs/admin/af-p4-dashboard.md), on the same core as PartnerSales.
 * A sale is a paid-lifecycle order paid inside the window; refunds are counted by refunded_at and never as sales.
 */
class PlatformSales
{
    public const DEFAULT = '7d';

    /** Window key => whole campus days. */
    public const RANGES = ['today' => 1, '7d' => 7, '30d' => 30, '90d' => 90];

    public const LABELS = ['today' => 'Today', '7d' => '7 days', '30d' => '30 days', '90d' => '90 days'];

    public readonly string $range;

    public readonly SalesWindow $window;

    private readonly SalesWindow $previous;

    /** An unknown or missing range falls back to 7 days. */
    public function __construct(?string $range)
    {
        $this->range = isset(self::RANGES[$range]) ? $range : self::DEFAULT;
        $this->window = new SalesWindow(self::RANGES[$this->range]);
        $this->previous = $this->window->previous();
    }

    /** @return array{current: array<string, int|null>, previous: array<string, int|null>, listed: int} */
    public function headline(): array
    {
        return [
            'current' => $this->totals($this->window),
            'previous' => $this->totals($this->previous),
            'listed' => Merchant::query()->where('is_active', true)->count(),
        ];
    }

    /**
     * How `$current` moved against `$previous`, as text and a trend for the arrow icon. A previous of 0 never divides: it says so instead.
     *
     * @return array{trend: 'up'|'down'|'flat'|'none', text: string}
     */
    public function compare(int $current, int $previous, string $noun): array
    {
        $today = $this->range === 'today';
        $period = $today ? 'yesterday' : 'previous '.$this->window->days.' days';
        if ($previous === 0) {
            return ['trend' => 'none', 'text' => 'No '.$noun.($today ? ' yesterday' : ' in the '.$period)];
        }
        $percent = (int) round(($current - $previous) / $previous * 100);
        $vs = ' vs '.$period;

        return match (true) {
            $percent > 0 => ['trend' => 'up', 'text' => '+'.$percent.'%'.$vs],
            $percent < 0 => ['trend' => 'down', 'text' => $percent.'%'.$vs],
            default => ['trend' => 'flat', 'text' => 'No change'.$vs],
        };
    }

    /** Platform sales of the window in sen: the denominator of a stall's share. */
    public function salesSen(): int
    {
        return (int) $this->sales($this->window)->sum('orders.total_sen');
    }

    /**
     * Every bucket of the window, zero-filled, oldest first: hourly for Today, daily else, campus time.
     *
     * @return list<array{start: \Carbon\CarbonImmutable, sales_sen: int, orders: int}>
     */
    public function series(): array
    {
        $unit = $this->range === 'today' ? 'hour' : 'day';
        $rows = $this->window->bucketed($this->sales($this->window), $unit)
            ->selectRaw('count(*) as orders, sum(orders.total_sen) as sales_sen')->get()->keyBy('bucket');

        $points = [];
        for ($start = $this->window->from; $start <= $this->window->to; $start = $start->add($unit, 1)) {
            $row = $rows->get($start->format('Y-m-d H:i:s'));
            $points[] = ['start' => $start, 'sales_sen' => (int) ($row->sales_sen ?? 0), 'orders' => (int) ($row->orders ?? 0)];
        }

        return $points;
    }

    /**
     * One row per shop that is listed or had a sale or refund in the window, with grouped figures
     * (orders_count, sales_sen, refunds_count, refund_sen, rating_average) and its partner loaded: a fixed number of queries.
     *
     * @return Builder<Merchant>
     */
    public function stalls(): Builder
    {
        $sales = $this->sales($this->window)->selectRaw('orders.merchant_id, count(*) as orders_count, sum(orders.total_sen) as sales_sen')->groupBy('orders.merchant_id');
        $refunds = $this->refunds($this->window)->selectRaw('orders.merchant_id, count(*) as refunds_count, sum(orders.total_sen) as refund_sen')->groupBy('orders.merchant_id');

        return Merchant::query()->with('user')->select('merchants.*')->withRatingAverage()
            ->selectRaw('coalesce(s.orders_count, 0) as orders_count, coalesce(s.sales_sen, 0) as sales_sen, coalesce(r.refunds_count, 0) as refunds_count, coalesce(r.refund_sen, 0) as refund_sen')
            ->leftJoinSub($sales, 's', 's.merchant_id', '=', 'merchants.id')
            ->leftJoinSub($refunds, 'r', 'r.merchant_id', '=', 'merchants.id')
            ->where(fn (Builder $q) => $q->where('merchants.is_active', true)->orWhereNotNull('s.merchant_id')->orWhereNotNull('r.merchant_id'));
    }

    /** @return array<string, int|null> */
    private function totals(SalesWindow $window): array
    {
        $sales = $this->sales($window)->selectRaw('count(*) as orders, coalesce(sum(orders.total_sen), 0) as sales, count(distinct orders.user_id) as students, count(distinct orders.merchant_id) as stalls')->first();
        $refunds = $this->refunds($window)->selectRaw('count(*) as refunds, coalesce(sum(orders.total_sen), 0) as refund')->first();
        $orders = (int) $sales->orders;

        return [
            'sales_sen' => (int) $sales->sales,
            'orders' => $orders,
            'average_order_sen' => $orders === 0 ? 0 : intdiv(2 * (int) $sales->sales + $orders, 2 * $orders), // half up, integers only
            'students' => (int) $sales->students,
            'stalls' => (int) $sales->stalls,
            'refunds' => (int) $refunds->refunds,
            'refund_sen' => (int) $refunds->refund,
        ];
    }

    private function sales(SalesWindow $window): QueryBuilder
    {
        return $window->sales(DB::table('orders'));
    }

    /** Orders refunded inside the window (they stay out of sales: their status left the chain). */
    private function refunds(SalesWindow $window): QueryBuilder
    {
        return DB::table('orders')->where('orders.status', OrderStatus::Refunded->value)->whereBetween('orders.refunded_at', $window->utc());
    }
}
