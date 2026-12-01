<?php

use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\User;

const ORDER_ENDPOINTS = [
    'list' => ['GET', '/api/v1/orders?scope=active'],
    'show' => ['GET', '/api/v1/orders/1'],
    'rate' => ['PUT', '/api/v1/order-items/1/rating'],
];

it('rejects calls without a token', function (string $method, string $uri) {
    $this->json($method, $uri)->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');
})->with(ORDER_ENDPOINTS);

it('rejects merchants and admins with 403 forbidden', function (string $method, string $uri, Role $role) {
    $this->json($method, $uri, ['stars' => 5], bearer(userWithRole($role)))
        ->assertForbidden()->assertJsonPath('code', 'forbidden');
})->with(ORDER_ENDPOINTS)->with([Role::Merchant, Role::Admin]);

it('rejects unverified emails', function (string $method, string $uri) {
    $this->json($method, $uri, ['stars' => 5], bearer(User::factory()->unverified()->create()))
        ->assertForbidden()->assertJsonPath('code', 'email_unverified');
})->with(ORDER_ENDPOINTS);

it('rejects deactivated accounts', function (string $method, string $uri) {
    $this->json($method, $uri, ['stars' => 5], bearer(User::factory()->deactivated()->create()))
        ->assertForbidden()->assertJsonPath('code', 'account_deactivated');
})->with(ORDER_ENDPOINTS);

it('throttles rating writes to 20 a minute per user, in the error envelope', function () {
    $student = User::factory()->create();
    $headers = bearer($student);
    $item = lineOf(mkOrder($student, OrderStatus::Collected));

    foreach (range(1, 20) as $i) {
        $this->putJson("/api/v1/order-items/{$item->id}/rating", ['stars' => 3], $headers)->assertOk();
    }
    $this->putJson("/api/v1/order-items/{$item->id}/rating", ['stars' => 3], $headers)
        ->assertTooManyRequests()->assertJsonPath('code', 'throttled')->assertJsonStructure(['retry_after']);

    // another student has their own bucket
    $this->putJson("/api/v1/order-items/{$item->id}/rating", ['stars' => 3], browseHeaders())->assertNotFound();
});
