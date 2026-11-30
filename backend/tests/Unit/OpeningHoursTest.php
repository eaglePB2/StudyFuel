<?php

use App\Models\MerchantHour;
use App\Support\OpeningHours;
use Carbon\CarbonImmutable;

const KL = 'Asia/Kuala_Lumpur';

/** A Monday row 08:00-17:00 with a 12:00-14:00 break unless overridden. */
function monday(array $override = []): MerchantHour
{
    return new MerchantHour(array_merge([
        'weekday' => 1, 'opens_at' => '08:00:00', 'closes_at' => '17:00:00',
        'break_starts_at' => '12:00:00', 'break_ends_at' => '14:00:00',
    ], $override));
}

/** Monday 2026-11-30 at the given wall-clock time in Kuala Lumpur. */
function mondayAt(string $time): CarbonImmutable
{
    return CarbonImmutable::parse("2026-11-30 {$time}", KL);
}

it('is open exactly at opens_at', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('08:00:00'), KL))->toBeTrue());
it('is closed one second before opens_at', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('07:59:59'), KL))->toBeFalse());
it('is closed exactly at closes_at', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('17:00:00'), KL))->toBeFalse());
it('is open one second before closes_at', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('16:59:59'), KL))->toBeTrue());
it('is closed exactly at break start', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('12:00:00'), KL))->toBeFalse());
it('is open one second before break start', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('11:59:59'), KL))->toBeTrue());
it('is closed one second before break end', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('13:59:59'), KL))->toBeFalse());
it('is open again exactly at break end', fn () => expect(OpeningHours::isOpen([monday()], mondayAt('14:00:00'), KL))->toBeTrue());

it('has no break when the break columns are null', function () {
    $row = monday(['break_starts_at' => null, 'break_ends_at' => null]);

    expect(OpeningHours::isOpen([$row], mondayAt('13:00:00'), KL))->toBeTrue();
});

it('ignores a break with only one column set', function (string $set) {
    $row = monday(['break_starts_at' => null, 'break_ends_at' => null, $set => $set === 'break_starts_at' ? '12:00:00' : '14:00:00']);

    expect(OpeningHours::isOpen([$row], mondayAt('12:30:00'), KL))->toBeTrue()
        ->and(OpeningHours::isOpen([$row], mondayAt('13:00:00'), KL))->toBeTrue();
})->with(['break_starts_at', 'break_ends_at']);

it('is closed when there is no row for today', function () {
    expect(OpeningHours::isOpen([], mondayAt('10:00:00'), KL))->toBeFalse();
});

it('is closed when only another weekday has a row', function () {
    expect(OpeningHours::isOpen([monday(['weekday' => 2])], mondayAt('10:00:00'), KL))->toBeFalse();
});

it('picks the row of today among several', function () {
    $rows = [monday(['weekday' => 2]), monday(['weekday' => 1, 'opens_at' => '09:00', 'closes_at' => '10:00'])];

    expect(OpeningHours::isOpen($rows, mondayAt('09:30:00'), KL))->toBeTrue()
        ->and(OpeningHours::isOpen($rows, mondayAt('10:30:00'), KL))->toBeFalse();
});

it('accepts HH:MM and HH:MM:SS strings', function () {
    $short = monday(['opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => '12:00', 'break_ends_at' => '14:00']);
    $long = monday();

    foreach (['08:00:00' => true, '12:00:00' => false, '14:00:00' => true, '17:00:00' => false] as $time => $open) {
        expect(OpeningHours::isOpen([$short], mondayAt($time), KL))->toBe($open)
            ->and(OpeningHours::isOpen([$long], mondayAt($time), KL))->toBe($open);
    }
});

it('converts the instant to the shop timezone (server clock UTC)', function () {
    // 2026-11-30 01:00 UTC is Monday 09:00 in Kuala Lumpur (UTC+8): open.
    $utc = CarbonImmutable::parse('2026-11-30 01:00:00', 'UTC');
    expect(OpeningHours::isOpen([monday()], $utc, KL))->toBeTrue()
        // Read as UTC itself it is Monday 01:00: closed.
        ->and(OpeningHours::isOpen([monday()], $utc, 'UTC'))->toBeFalse();
});

it('rolls the weekday over with the timezone', function () {
    // 2026-11-29 17:00 UTC is still Sunday in UTC but Monday 01:00 in Kuala Lumpur.
    $instant = CarbonImmutable::parse('2026-11-29 17:00:00', 'UTC');
    $allDay = monday(['opens_at' => '00:00', 'closes_at' => '23:59:59', 'break_starts_at' => null, 'break_ends_at' => null]);
    $sunday = monday(['weekday' => 7, 'opens_at' => '00:00', 'closes_at' => '23:59:59', 'break_starts_at' => null, 'break_ends_at' => null]);

    expect(OpeningHours::isOpen([$allDay], $instant, KL))->toBeTrue()       // Monday there
        ->and(OpeningHours::isOpen([$sunday], $instant, KL))->toBeFalse()
        ->and(OpeningHours::isOpen([$allDay], $instant, 'UTC'))->toBeFalse() // Sunday in UTC
        ->and(OpeningHours::isOpen([$sunday], $instant, 'UTC'))->toBeTrue();
});

it('defaults to config studyfuel.timezone', function () {
    config(['studyfuel.timezone' => KL]);
    $utc = CarbonImmutable::parse('2026-11-30 01:00:00', 'UTC'); // Monday 09:00 KL

    expect(OpeningHours::isOpen([monday()], $utc))->toBeTrue();

    config(['studyfuel.timezone' => 'UTC']); // Monday 01:00 UTC: before opening
    expect(OpeningHours::isOpen([monday()], $utc))->toBeFalse();
});
