<?php

use App\Enums\OrderStatus;
use App\Models\User;
use App\Providers\AppServiceProvider;

it('allows only forward moves along paid > preparing > ready > collected', function (OrderStatus $from, OrderStatus $to, bool $ok) {
    expect($from->canAdvanceTo($to))->toBe($ok);
})->with([
    [OrderStatus::Paid, OrderStatus::Preparing, true],
    [OrderStatus::Paid, OrderStatus::Collected, true],
    [OrderStatus::Preparing, OrderStatus::Ready, true],
    [OrderStatus::Ready, OrderStatus::Collected, true],
    [OrderStatus::Paid, OrderStatus::Paid, false],
    [OrderStatus::Ready, OrderStatus::Preparing, false],
    [OrderStatus::Collected, OrderStatus::Paid, false],
    [OrderStatus::PendingPayment, OrderStatus::Paid, false],
    [OrderStatus::Expired, OrderStatus::Preparing, false],
    [OrderStatus::Failed, OrderStatus::Collected, false],
    [OrderStatus::Cancelled, OrderStatus::Ready, false],
    [OrderStatus::Paid, OrderStatus::Failed, false],
]);

it('knows the active statuses, the chain and each step\'s timestamp', function () {
    expect(OrderStatus::active())->toBe([OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready])
        ->and(OrderStatus::Collected->isActive())->toBeFalse()
        ->and(OrderStatus::PendingPayment->isPaidOrLater())->toBeFalse()
        ->and(array_map(fn ($s) => $s->timestampColumn(), OrderStatus::chain()))
        ->toBe(['paid_at', 'preparing_at', 'marked_ready_at', 'collected_at'])
        ->and(OrderStatus::Paid->stepsTo(OrderStatus::Ready))->toBe([OrderStatus::Preparing, OrderStatus::Ready]);
});

it('registers the dev command only in local and testing', function (string $env, bool $on) {
    expect(AppServiceProvider::devCommandsEnabled($env))->toBe($on);
})->with([['local', true], ['testing', true], ['production', false], ['staging', false]]);

it('shortens reviewer names', function (string $name, string $expected) {
    expect((new User(['name' => $name]))->reviewerName())->toBe($expected);
})->with([
    ['Aina binti Rahman', 'Aina R.'],
    ['Aina', 'Aina'],
    ["  Aina \t  binti   rahman  ", 'Aina R.'],
    ['Zoë Ångström', 'Zoë Å.'],
    ['li wei', 'li W.'],
    ['', ''],
]);
