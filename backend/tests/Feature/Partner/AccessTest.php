<?php

use App\Enums\Role;
use App\Models\Merchant;
use App\Models\User;

const PARTNER_ENDPOINTS = [
    'list' => ['GET', '/api/v1/partner/orders?scope=active'],
    'show' => ['GET', '/api/v1/partner/orders/1'],
    'advance' => ['POST', '/api/v1/partner/orders/1/advance'],
    'handover' => ['POST', '/api/v1/partner/handover'],
];

it('rejects calls without a token', function (string $method, string $uri) {
    $this->json($method, $uri)->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');
})->with(PARTNER_ENDPOINTS);

it('rejects students and admins with 403 forbidden', function (string $method, string $uri, Role $role) {
    $this->json($method, $uri, ['status' => 'ready', 'code' => 'SF-ABCD22'], bearer(userWithRole($role)))
        ->assertForbidden()->assertJsonPath('code', 'forbidden');
})->with(PARTNER_ENDPOINTS)->with([Role::Student, Role::Admin]);

it('rejects a merchant account without a shop', function (string $method, string $uri) {
    $this->json($method, $uri, ['status' => 'ready', 'code' => 'SF-ABCD22'], bearer(userWithRole(Role::Merchant)))
        ->assertForbidden()->assertJsonPath('code', 'forbidden');
})->with(PARTNER_ENDPOINTS);

it('rejects unverified emails', function (string $method, string $uri) {
    $user = User::factory()->unverified()->create();
    $user->forceFill(['role' => Role::Merchant])->save();
    Merchant::factory()->create(['user_id' => $user->id]);

    $this->json($method, $uri, [], bearer($user))->assertForbidden()->assertJsonPath('code', 'email_unverified');
})->with(PARTNER_ENDPOINTS);

it('rejects deactivated accounts', function (string $method, string $uri) {
    $user = User::factory()->deactivated()->create();
    $user->forceFill(['role' => Role::Merchant])->save();
    Merchant::factory()->create(['user_id' => $user->id]);

    $this->json($method, $uri, [], bearer($user))->assertForbidden()->assertJsonPath('code', 'account_deactivated');
})->with(PARTNER_ENDPOINTS);

it('throttles advance to 60 a minute per user', function () {
    $headers = bearer(mkShop()->user);

    foreach (range(1, 60) as $i) {
        $this->postJson('/api/v1/partner/orders/999999/advance', ['status' => 'ready'], $headers)->assertNotFound();
    }
    $this->postJson('/api/v1/partner/orders/999999/advance', ['status' => 'ready'], $headers)
        ->assertTooManyRequests()->assertJsonPath('code', 'throttled')->assertJsonStructure(['retry_after']);

    // another stall has its own bucket
    $this->postJson('/api/v1/partner/orders/999999/advance', ['status' => 'ready'], bearer(mkShop()->user))->assertNotFound();
});

it('throttles handover to 30 a minute per user', function () {
    $headers = bearer(mkShop()->user);

    foreach (range(1, 30) as $i) {
        $this->postJson('/api/v1/partner/handover', ['code' => 'SF-ABCD22'], $headers)->assertNotFound();
    }
    $this->postJson('/api/v1/partner/handover', ['code' => 'SF-ABCD22'], $headers)
        ->assertTooManyRequests()->assertJsonPath('code', 'throttled')->assertJsonStructure(['retry_after']);

    $this->postJson('/api/v1/partner/handover', ['code' => 'SF-ABCD22'], bearer(mkShop()->user))->assertNotFound();
});

it('keeps the advance and handover buckets apart', function () {
    $headers = bearer(mkShop()->user);
    foreach (range(1, 30) as $i) {
        $this->postJson('/api/v1/partner/handover', ['code' => 'SF-ABCD22'], $headers);
    }

    $this->postJson('/api/v1/partner/orders/999999/advance', ['status' => 'ready'], $headers)->assertNotFound();
});
