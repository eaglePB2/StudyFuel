<?php

use App\Support\OpeningHours;
use Carbon\CarbonImmutable;

function untilClose(array $row, string $time): ?int
{
    $hours = [(object) ($row + ['weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => null, 'break_ends_at' => null])];

    // 2026-11-30 is a Monday.
    return OpeningHours::secondsUntilClose($hours, CarbonImmutable::parse("2026-11-30 {$time}", 'Asia/Kuala_Lumpur'));
}

it('counts the seconds to closing time while open', function () {
    expect(untilClose([], '08:00:00'))->toBe(9 * 3600)
        ->and(untilClose([], '16:30:00'))->toBe(1800)
        ->and(untilClose([], '16:59:59'))->toBe(1);
});

it('is null at and after closing time, and before opening', function () {
    expect(untilClose([], '17:00:00'))->toBeNull()
        ->and(untilClose([], '07:59:59'))->toBeNull();
});

it('counts to the start of the break when that comes first', function () {
    $break = ['break_starts_at' => '12:00', 'break_ends_at' => '14:00'];

    expect(untilClose($break, '11:30:00'))->toBe(1800)
        ->and(untilClose($break, '11:59:59'))->toBe(1)
        ->and(untilClose($break, '12:00:00'))->toBeNull() // on break
        ->and(untilClose($break, '13:59:59'))->toBeNull()
        ->and(untilClose($break, '14:00:00'))->toBe(3 * 3600); // open again, next stop is closing
});

it('ignores a break with only one end set', function () {
    expect(untilClose(['break_starts_at' => '12:00'], '11:00:00'))->toBe(6 * 3600);
});

it('is null on a day without a row', function () {
    $hours = [(object) ['weekday' => 2, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => null, 'break_ends_at' => null]];

    expect(OpeningHours::secondsUntilClose($hours, CarbonImmutable::parse('2026-11-30 10:00', 'Asia/Kuala_Lumpur')))->toBeNull();
});

it('uses the campus timezone, not the clock zone', function () {
    // 02:00 UTC is 10:00 in Kuala Lumpur.
    $hours = [(object) ['weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => null, 'break_ends_at' => null]];

    expect(OpeningHours::secondsUntilClose($hours, CarbonImmutable::parse('2026-11-30 02:00', 'UTC')))->toBe(7 * 3600);
});
