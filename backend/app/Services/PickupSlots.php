<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Models\Merchant;
use App\Models\Order;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;

/** The pickup-slot rules of docs/api/pickup-slots-v1.md: the grid (pure, from opening hours) and the capacity count. */
final class PickupSlots
{
    private const STEP = 15;

    /**
     * Slot starts for today, ascending. Empty when the stall is not orderable now. Expects `hours` loaded.
     *
     * @return list<CarbonImmutable>
     */
    public static function grid(Merchant $merchant, CarbonImmutable $now): array
    {
        return CheckoutQuoter::blocking($merchant) === null ? self::gridFor($merchant->hours, $now) : [];
    }

    /**
     * The grid from today's hours row alone (no blocking rules, no database).
     *
     * @param  iterable<object>  $hours
     * @return list<CarbonImmutable>
     */
    public static function gridFor(iterable $hours, CarbonImmutable $now): array
    {
        $local = $now->setTimezone(config('studyfuel.timezone'));
        $row = collect($hours)->first(fn ($h) => (int) $h->weekday === $local->dayOfWeekIso);
        if ($row === null) {
            return [];
        }

        $slot = $local->addMinutes(config('studyfuel.prep_minutes'));
        $slot = $slot->second > 0 || $slot->micro > 0 ? $slot->startOfMinute()->addMinute() : $slot;
        $slot = $slot->addMinutes((self::STEP - $slot->minute % self::STEP) % self::STEP);

        $closes = $local->setTimeFromTimeString($row->closes_at);
        $hasBreak = $row->break_starts_at !== null && $row->break_ends_at !== null;
        $breakStarts = $hasBreak ? $local->setTimeFromTimeString($row->break_starts_at) : null;
        $breakEnds = $hasBreak ? $local->setTimeFromTimeString($row->break_ends_at) : null;

        $slots = [];
        for (; $slot <= $closes; $slot = $slot->addMinutes(self::STEP)) {
            if (! $hasBreak || $slot < $breakStarts || $slot >= $breakEnds) {
                $slots[] = $slot;
            }
        }

        return $slots;
    }

    /** True when `$slot` is a slot of the stall's current grid. */
    public static function onGrid(Merchant $merchant, CarbonImmutable $slot, CarbonImmutable $now): bool
    {
        return collect(self::grid($merchant, $now))->contains(fn (CarbonImmutable $s) => $s->getTimestamp() === $slot->getTimestamp());
    }

    /** Places taken in one slot, not counting order `$exceptOrderId` (the one being captured). */
    public static function occupied(int $merchantId, CarbonImmutable $slot, ?int $exceptOrderId = null): int
    {
        return self::occupying($merchantId)->where('pickup_at', $slot->utc())->when($exceptOrderId, fn (Builder $q, int $id) => $q->whereKeyNot($id))->count();
    }

    public static function isFull(Merchant $merchant, CarbonImmutable $slot, ?int $exceptOrderId = null): bool
    {
        return self::occupied($merchant->id, $slot, $exceptOrderId) >= $merchant->slot_capacity;
    }

    /**
     * The quote's `slots`: every grid slot with `available` (one query for all places taken).
     *
     * @return list<array{pickup_at: string, available: bool}>
     */
    public static function listing(Merchant $merchant, CarbonImmutable $now): array
    {
        $grid = self::grid($merchant, $now);
        if ($grid === []) {
            return [];
        }

        $taken = self::occupying($merchant->id)->whereIn('pickup_at', array_map(fn ($s) => $s->utc(), $grid))
            ->groupBy('pickup_at')->selectRaw('pickup_at, count(*) as taken')->toBase()->pluck('taken', 'pickup_at');

        return array_map(fn (CarbonImmutable $s) => [
            'pickup_at' => $s->toIso8601String(),
            'available' => ($taken[$s->utc()->format('Y-m-d H:i:s')] ?? 0) < $merchant->slot_capacity,
        ], $grid);
    }

    /** Orders that hold a place: paid-or-in-progress, or unpaid but still alive (not expired, or already charged). @return Builder<Order> */
    private static function occupying(int $merchantId): Builder
    {
        return Order::query()->where('merchant_id', $merchantId)->where(fn (Builder $q) => $q
            ->whereIn('status', [OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready])
            ->orWhere(fn (Builder $p) => $p->where('status', OrderStatus::PendingPayment)
                ->where(fn (Builder $alive) => $alive->where('expires_at', '>', now())
                    ->orWhereHas('payment', fn (Builder $c) => $c->whereNotNull('capture_id')))));
    }
}
