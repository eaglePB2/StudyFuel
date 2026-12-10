<?php

namespace App\Services;

use App\Enums\OrderStatus;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Query\Builder as QueryBuilder;

/**
 * The query core shared by PartnerSales and PlatformSales: a window of whole campus days, closed on both ends
 * [from, to] in whole seconds, and the one definition of a sale (paid at some point and still on the paid lifecycle).
 * The previous window is this one shifted back whole calendar days. paid_at is stored in UTC, so bounds are queried
 * in UTC and orders are bucketed after converting paid_at to the campus zone.
 */
final class SalesWindow
{
    public const LOCAL = "orders.paid_at AT TIME ZONE 'UTC' AT TIME ZONE ?";

    public readonly string $zone;

    public readonly CarbonImmutable $from;

    public readonly CarbonImmutable $to;

    /** `$days` whole campus days ending at `$to` (default now): 1 = from midnight to now. */
    public function __construct(public readonly int $days, ?CarbonImmutable $to = null)
    {
        $this->zone = config('studyfuel.timezone');
        $this->to = ($to ?? CarbonImmutable::now($this->zone))->setTimezone($this->zone)->startOfSecond();
        $this->from = $this->to->startOfDay()->subDays($days - 1);
    }

    /** Same length, shifted back by its own length (Today: yesterday from midnight to the same time of day). */
    public function previous(): self
    {
        return new self($this->days, $this->to->subDays($this->days));
    }

    /** @return array{string, string} the bounds as UTC wall-clock strings */
    public function utc(): array
    {
        return [$this->from->utc()->format('Y-m-d H:i:s'), $this->to->utc()->format('Y-m-d H:i:s')];
    }

    /**
     * Restricts an orders query to the sales of this window.
     *
     * @template T of QueryBuilder|Builder
     *
     * @param  T  $orders
     * @return T
     */
    public function sales(QueryBuilder|Builder $orders): QueryBuilder|Builder
    {
        return $orders->whereNotNull('orders.paid_at')->whereIn('orders.status', array_column(OrderStatus::chain(), 'value'))
            ->whereBetween('orders.paid_at', $this->utc());
    }

    /** Adds the campus-time `bucket` (date_trunc of `$unit`: hour or day) as a select and the group by. */
    public function bucketed(QueryBuilder $sales, string $unit): QueryBuilder
    {
        return $sales->selectRaw('date_trunc(?, '.self::LOCAL.') as bucket', [$unit, $this->zone])->groupBy('bucket');
    }
}
