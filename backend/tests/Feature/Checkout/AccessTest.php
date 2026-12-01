<?php

use App\Enums\Role;
use App\Models\Order;
use App\Models\User;

const ENDPOINTS = [
    'quote' => ['POST', '/api/v1/checkout/quote'],
    'create' => ['POST', '/api/v1/orders'],
    'show' => ['GET', '/api/v1/orders/1'],
    'capture' => ['POST', '/api/v1/orders/1/capture'],
    'cancel' => ['POST', '/api/v1/orders/1/cancel'],
];

it('rejects calls without a token', function (string $method, string $uri) {
    $this->json($method, $uri)->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');
})->with(ENDPOINTS);

it('rejects non-student roles with 403 forbidden', function (string $method, string $uri, Role $role) {
    $this->json($method, $uri, [], bearer(userWithRole($role)))
        ->assertForbidden()->assertJsonPath('code', 'forbidden');
})->with(ENDPOINTS)->with([Role::Merchant, Role::Admin]);

it('rejects unverified emails', function (string $method, string $uri) {
    $this->json($method, $uri, [], bearer(User::factory()->unverified()->create()))
        ->assertForbidden()->assertJsonPath('code', 'email_unverified');
})->with(ENDPOINTS);

it('rejects deactivated accounts', function (string $method, string $uri) {
    $this->json($method, $uri, [], bearer(User::factory()->deactivated()->create()))
        ->assertForbidden()->assertJsonPath('code', 'account_deactivated');
})->with(ENDPOINTS);

it('hides another student\'s order as 404 not_found', function (string $method, string $suffix) {
    $order = Order::factory()->create();

    $this->json($method, "/api/v1/orders/{$order->id}{$suffix}", [], browseHeaders())
        ->assertNotFound()->assertJsonPath('code', 'not_found');
})->with([['GET', ''], ['POST', '/capture'], ['POST', '/cancel']]);

it('answers 404 for an unknown or non-numeric order id', function () {
    $this->getJson('/api/v1/orders/999999', browseHeaders())->assertNotFound()->assertJsonPath('code', 'not_found');
    $this->getJson('/api/v1/orders/abc', browseHeaders())->assertNotFound()->assertJsonPath('code', 'not_found');
});
