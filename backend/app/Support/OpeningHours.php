<?php

namespace App\Support;

use Carbon\CarbonImmutable;

/**
 * Pure opening-state rule for a shop (docs/api/browse-v1.md, `is_open_now`).
 *
 * Boundaries: open at `opens_at` (inclusive) until `closes_at` (exclusive). A break closes the shop from
 * `break_starts_at` (inclusive) until `break_ends_at` (exclusive, open again at that instant). Ranges are
 * same-day only (closes_at after opens_at; overnight is not supported). A break with only one of its two
 * columns set is ignored.
 */
final class OpeningHours
{
    /**
     * @param  iterable<object>  $hours  merchant_hours rows (open days only): weekday, opens_at, closes_at, break_*
     * @param  string|null  $timezone  defaults to config('studyfuel.timezone')
     */
    public static function isOpen(iterable $hours, CarbonImmutable $now, ?string $timezone = null): bool
    {
        $local = $now->setTimezone($timezone ?? config('studyfuel.timezone'));
        $seconds = $local->hour * 3600 + $local->minute * 60 + $local->second;

        foreach ($hours as $row) {
            if ((int) $row->weekday !== $local->dayOfWeekIso) {
                continue;
            }

            if ($seconds < self::seconds($row->opens_at) || $seconds >= self::seconds($row->closes_at)) {
                return false;
            }

            if ($row->break_starts_at !== null && $row->break_ends_at !== null
                && $seconds >= self::seconds($row->break_starts_at)
                && $seconds < self::seconds($row->break_ends_at)) {
                return false;
            }

            return true;
        }

        return false; // no row for today = closed
    }

    /**
     * While open: seconds until the shop next stops taking orders (closing time, or the start of today's break
     * if that comes first). Null when closed now. At the exact closing/break instant the shop is closed (null).
     *
     * @param  iterable<object>  $hours
     */
    public static function secondsUntilClose(iterable $hours, CarbonImmutable $now, ?string $timezone = null): ?int
    {
        if (! self::isOpen($hours, $now, $timezone)) {
            return null;
        }

        $local = $now->setTimezone($timezone ?? config('studyfuel.timezone'));
        $seconds = $local->hour * 3600 + $local->minute * 60 + $local->second;

        foreach ($hours as $row) {
            if ((int) $row->weekday !== $local->dayOfWeekIso) {
                continue;
            }

            $stops = [self::seconds($row->closes_at)];
            if ($row->break_starts_at !== null && $row->break_ends_at !== null && $seconds < self::seconds($row->break_starts_at)) {
                $stops[] = self::seconds($row->break_starts_at);
            }

            return min($stops) - $seconds;
        }

        return null; // unreachable: isOpen() found a row for today
    }

    /** 'HH:MM' or 'HH:MM:SS' as seconds since midnight. */
    private static function seconds(string $time): int
    {
        [$h, $m, $s] = array_map('intval', explode(':', $time)) + [0, 0, 0];

        return $h * 3600 + $m * 60 + $s;
    }
}
