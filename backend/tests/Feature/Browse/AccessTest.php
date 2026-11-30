<?php

use App\Enums\Role;
use App\Models\User;

function browseEndpoints(): array
{
    return [
        'merchants' => '/api/v1/merchants',
        'merchant detail' => '/api/v1/merchants/1',
        'foods' => '/api/v1/foods',
        'food detail' => '/api/v1/foods/1',
        'popular tags' => '/api/v1/tags/popular',
    ];
}

it('rejects a request without a token (401 unauthenticated)', function (string $url) {
    $this->getJson($url)->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');
})->with(browseEndpoints());

it('rejects an unverified account (403 email_unverified)', function (string $url) {
    $this->getJson($url, browseHeaders(User::factory()->unverified()->create()))
        ->assertForbidden()->assertJsonPath('code', 'email_unverified');
})->with(browseEndpoints());

it('rejects a deactivated account (403 account_deactivated)', function (string $url) {
    $this->getJson($url, browseHeaders(User::factory()->deactivated()->create()))
        ->assertForbidden()->assertJsonPath('code', 'account_deactivated');
})->with(browseEndpoints());

it('lets every role read browse', function (Role $role) {
    $shop = mkShop();
    $food = mkFood($shop, [], ['rice']);
    $user = User::factory()->create();
    $user->forceFill(['role' => $role])->save();
    $headers = browseHeaders($user);

    foreach (['/api/v1/merchants', "/api/v1/merchants/{$shop->id}", '/api/v1/foods', "/api/v1/foods/{$food->id}", '/api/v1/tags/popular'] as $url) {
        $this->getJson($url, $headers)->assertOk();
    }
})->with(Role::cases());
