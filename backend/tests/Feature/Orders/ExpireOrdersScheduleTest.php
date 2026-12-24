<?php

use Illuminate\Console\Scheduling\Event;
use Illuminate\Console\Scheduling\Schedule;

it('schedules orders:expire to run every minute', function () {
    $events = collect(app(Schedule::class)->events())
        ->filter(fn (Event $e) => str_contains($e->command, 'orders:expire'));

    expect($events)->toHaveCount(1)
        ->and($events->first()->expression)->toBe('* * * * *');
});
