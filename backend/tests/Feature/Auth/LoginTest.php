<?php

use App\Models\User;

function loginBody(array $override = []): array
{
    return array_merge(['email' => 'aina@student.example.edu', 'password' => 'password', 'device_name' => 'Pixel 8'], $override);
}

beforeEach(fn () => User::factory()->create(['email' => 'aina@student.example.edu']));

it('logs in and returns a token and the user', function () {
    $this->postJson(AUTH.'/login', loginBody())
        ->assertOk()
        ->assertJsonStructure(['token', 'user' => ['id', 'email', 'role', 'email_verified']])
        ->assertJsonPath('user.email_verified', true);
});

it('is case-insensitive on the email', function () {
    $this->postJson(AUTH.'/login', loginBody(['email' => 'AINA@Student.Example.edu']))->assertOk();
});

it('lets an unverified student in with a token', function () {
    User::query()->update(['email_verified_at' => null]);

    $this->postJson(AUTH.'/login', loginBody())
        ->assertOk()->assertJsonPath('user.email_verified', false)->assertJsonStructure(['token']);
});

it('answers wrong password and unknown email identically', function () {
    $wrong = $this->postJson(AUTH.'/login', loginBody(['password' => 'nope']));
    $unknown = $this->postJson(AUTH.'/login', loginBody(['email' => 'ghost@student.example.edu']));

    $wrong->assertUnprocessable()->assertJsonPath('code', 'invalid_credentials')->assertJsonMissingPath('errors');
    expect($unknown->status())->toBe($wrong->status())->and($unknown->json())->toBe($wrong->json());
});

it('rejects a deactivated account with 403 account_deactivated', function () {
    User::query()->update(['deactivated_at' => now()]);

    $this->postJson(AUTH.'/login', loginBody())->assertForbidden()->assertJsonPath('code', 'account_deactivated');
});

it('does not reveal deactivation to someone with the wrong password', function () {
    User::query()->update(['deactivated_at' => now()]);

    $this->postJson(AUTH.'/login', loginBody(['password' => 'nope']))->assertJsonPath('code', 'invalid_credentials');
});

it('validates required fields', function () {
    $this->postJson(AUTH.'/login', [])->assertUnprocessable()
        ->assertJsonValidationErrors(['email', 'password', 'device_name']);
});

it('throttles to 5 per minute per email and IP, with code and retry_after', function () {
    for ($i = 0; $i < 5; $i++) {
        $this->postJson(AUTH.'/login', loginBody(['password' => 'nope']))->assertUnprocessable();
    }

    $this->postJson(AUTH.'/login', loginBody())
        ->assertTooManyRequests()
        ->assertJsonPath('code', 'throttled')
        ->assertJsonStructure(['message', 'code', 'retry_after']);

    // A different email is a different bucket.
    $this->postJson(AUTH.'/login', loginBody(['email' => 'other@student.example.edu']))->assertUnprocessable();
});
