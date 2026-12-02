<?php

use App\Models\User;
use Illuminate\Support\Facades\Route;

it('returns the current user on /me', function () {
    $user = User::factory()->create(['phone' => '+60123456789']);

    $this->getJson(AUTH.'/me', bearer($user))
        ->assertOk()
        ->assertExactJson(['user' => [
            'id' => $user->id, 'name' => $user->name, 'email' => $user->email, 'phone' => '+60123456789',
            'role' => 'student', 'email_verified' => true,
            'created_at' => $user->created_at->toIso8601ZuluString(),
            'avatar_url' => null,
        ]]);
});

it('returns null phone for accounts without one', function () {
    $user = User::factory()->create(['phone' => null]);

    $this->getJson(AUTH.'/me', bearer($user))->assertJsonPath('user.phone', null);
});

it('answers 401 unauthenticated for missing, bogus and expired tokens', function () {
    $user = User::factory()->create();
    $headers = bearer($user);

    $this->getJson(AUTH.'/me')->assertUnauthorized()->assertJsonPath('code', 'unauthenticated')->assertJsonStructure(['message']);
    $this->getJson(AUTH.'/me', ['Authorization' => 'Bearer 1|bogus'])->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');

    $this->travel(43200 + 1)->minutes();
    $this->getJson(AUTH.'/me', $headers)->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');
});

it('sets the token expiry to 30 days', function () {
    expect(config('sanctum.expiration'))->toBe(43200);
});

it('logout revokes the current token only', function () {
    $user = User::factory()->create();
    $a = bearer($user);
    $b = bearer($user);

    $this->postJson(AUTH.'/logout', [], $a)->assertNoContent();

    $this->getJson(AUTH.'/me', $a)->assertUnauthorized();
    $this->getJson(AUTH.'/me', $b)->assertOk();
    expect($user->tokens()->count())->toBe(1);
});

it('requires auth on logout, me, verify and resend', function (string $method, string $path) {
    $this->json($method, AUTH.$path)->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');
})->with([['POST', '/logout'], ['GET', '/me'], ['POST', '/email/verify'], ['POST', '/email/resend']]);

it('blocks authenticated calls from a deactivated account even with an old token', function () {
    $user = User::factory()->create();
    $headers = bearer($user);
    $user->forceFill(['deactivated_at' => now()])->save();

    foreach ([['GET', '/me'], ['POST', '/logout'], ['POST', '/email/verify'], ['POST', '/email/resend']] as [$m, $p]) {
        $this->json($m, AUTH.$p, [], $headers)->assertForbidden()->assertJsonPath('code', 'account_deactivated');
    }
});

it('removed the stock /api/user route', function () {
    $this->getJson('/api/user', bearer(User::factory()->create()))->assertNotFound();
});

it('replaces the stock verified middleware with 403 email_unverified', function () {
    Route::middleware(['auth:sanctum', 'verified'])->get('/api/_verified-probe', fn () => ['ok' => true]);

    $this->getJson('/api/_verified-probe', bearer(User::factory()->unverified()->create()))
        ->assertForbidden()->assertJsonPath('code', 'email_unverified')->assertJsonStructure(['message']);

    $this->getJson('/api/_verified-probe', bearer(User::factory()->create()))->assertOk();
});
