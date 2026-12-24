<?php

use App\Enums\Role;
use App\Models\Merchant;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

const MENU_ENDPOINTS = [
    'list' => ['GET', MENU],
    'create' => ['POST', MENU],
    'show' => ['GET', MENU.'/1'],
    'patch' => ['PATCH', MENU.'/1'],
    'delete' => ['DELETE', MENU.'/1'],
    'image' => ['POST', MENU.'/1/image'],
    'image delete' => ['DELETE', MENU.'/1/image'],
    'tags' => ['GET', '/api/v1/partner/tags'],
];

it('rejects calls without a token', function (string $method, string $uri) {
    $this->json($method, $uri)->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');
})->with(MENU_ENDPOINTS);

it('rejects students and admins with 403 forbidden', function (string $method, string $uri, Role $role) {
    $this->json($method, $uri, [], bearer(userWithRole($role)))->assertForbidden()->assertJsonPath('code', 'forbidden');
})->with(MENU_ENDPOINTS)->with([Role::Student, Role::Admin]);

it('rejects a merchant account without a shop', function (string $method, string $uri) {
    $this->json($method, $uri, [], bearer(userWithRole(Role::Merchant)))->assertForbidden()->assertJsonPath('code', 'forbidden');
})->with(MENU_ENDPOINTS);

it('rejects unverified emails', function (string $method, string $uri) {
    $user = User::factory()->unverified()->create();
    $user->forceFill(['role' => Role::Merchant])->save();
    Merchant::factory()->create(['user_id' => $user->id]);

    $this->json($method, $uri, [], bearer($user))->assertForbidden()->assertJsonPath('code', 'email_unverified');
})->with(MENU_ENDPOINTS);

it('rejects deactivated accounts', function (string $method, string $uri) {
    $user = User::factory()->deactivated()->create();
    $user->forceFill(['role' => Role::Merchant])->save();
    Merchant::factory()->create(['user_id' => $user->id]);

    $this->json($method, $uri, [], bearer($user))->assertForbidden()->assertJsonPath('code', 'account_deactivated');
})->with(MENU_ENDPOINTS);

it('answers 404 for another shop\'s food and for a deleted food', function (string $method, string $suffix) {
    Storage::fake('local');
    $shop = mkShop();
    $other = mkFood(mkShop(), ['stock' => 7]);
    $deleted = mkFood($shop);
    $deleted->delete();
    $headers = bearer($shop->user);
    $body = $suffix === '/image' && $method === 'POST' ? ['image' => UploadedFile::fake()->createWithContent('a.jpg', imageBytes('jpeg', 300, 300))] : ['stock' => 3];

    foreach ([$other, $deleted] as $food) {
        $this->json($method, MENU.'/'.$food->id.$suffix, $body, $headers)->assertNotFound()->assertJsonPath('code', 'not_found');
    }
    expect($other->fresh()->stock)->not->toBe(3);
})->with([
    'show' => ['GET', ''],
    'patch' => ['PATCH', ''],
    'delete' => ['DELETE', ''],
    'image' => ['POST', '/image'],
    'image delete' => ['DELETE', '/image'],
]);

it('lets a deactivated shop still edit its menu', function () {
    $shop = mkShop(['is_active' => false]);
    $food = mkFood($shop, ['stock' => 9]);

    $this->patchJson(MENU.'/'.$food->id, ['stock' => 20], bearer($shop->user))->assertOk()->assertJsonPath('data.stock', 20);
});

it('throttles creates, patches and deletes together at 60 a minute per user', function () {
    $shop = mkShop();
    $headers = bearer($shop->user);

    foreach (range(1, 60) as $i) {
        $this->patchJson(MENU.'/999999', ['stock' => 1], $headers)->assertNotFound();
    }
    $this->postJson(MENU, [], $headers)->assertTooManyRequests()->assertJsonPath('code', 'throttled');
    $this->deleteJson(MENU.'/999999', [], $headers)->assertTooManyRequests();
    $this->getJson(MENU, $headers)->assertOk(); // reads are not throttled

    $this->patchJson(MENU.'/999999', ['stock' => 1], bearer(mkShop()->user))->assertNotFound();
});
