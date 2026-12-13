<?php

use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\User;

it('counts only the students own collected orders', function () {
    $student = User::factory()->create(['created_at' => '2026-11-28 02:00:00']); // UTC
    $food = mkFood(mkShop());
    foreach ([OrderStatus::Collected, OrderStatus::Collected, OrderStatus::Ready, OrderStatus::Paid, OrderStatus::PendingPayment] as $s) {
        mkOrder($student, $s, [], $food);
    }
    mkOrder(User::factory()->create(), OrderStatus::Collected, [], $food);

    $this->getJson('/api/v1/me/stats', bearer($student))->assertOk()
        ->assertExactJson(['data' => ['orders_collected' => 2, 'member_since' => '2026-11-28T10:00:00+08:00']]);
});

it('counts a refunded order only when it was picked up first', function () {
    $student = User::factory()->create();
    $food = mkFood(mkShop());
    mkOrder($student, OrderStatus::Collected, [], $food);
    mkOrder($student, OrderStatus::Refunded, ['collected_at' => now()], $food);
    mkOrder($student, OrderStatus::Refunded, ['collected_at' => null], $food);
    foreach ([OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready] as $s) {
        mkOrder($student, $s, [], $food);
    }

    $this->getJson('/api/v1/me/stats', bearer($student))->assertJsonPath('data.orders_collected', 2);
});

it('reports zero for a new student and works unverified', function () {
    $this->getJson('/api/v1/me/stats', bearer(User::factory()->unverified()->create()))->assertOk()
        ->assertJsonPath('data.orders_collected', 0);
});

it('uses the configured timezone', function () {
    config(['studyfuel.timezone' => 'UTC']);
    $student = User::factory()->create(['created_at' => '2026-11-28 02:00:00']);

    $this->getJson('/api/v1/me/stats', bearer($student))->assertJsonPath('data.member_since', '2026-11-28T02:00:00+00:00');
});

it('is student only', function (Role $role) {
    $this->getJson('/api/v1/me/stats', bearer(userWithRole($role)))->assertForbidden()->assertJsonPath('code', 'forbidden');
})->with([Role::Merchant, Role::Admin]);

it('requires auth and an active account', function () {
    $this->getJson('/api/v1/me/stats')->assertUnauthorized();
    $this->getJson('/api/v1/me/stats', bearer(User::factory()->deactivated()->create()))
        ->assertForbidden()->assertJsonPath('code', 'account_deactivated');
});
