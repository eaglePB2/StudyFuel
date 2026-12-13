<?php

use App\Enums\Role;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

const ME = '/api/v1/me';

beforeEach(function () {
    $this->user = User::factory()->create(['name' => 'Aina', 'phone' => '+60123456789']);
    $this->headers = bearer($this->user);
});

it('updates name and phone and answers with the user', function () {
    $this->patchJson(ME, ['name' => '  Aina Rahman  ', 'phone' => '019-876 5432'], $this->headers)
        ->assertOk()->assertJsonPath('user.name', 'Aina Rahman')->assertJsonPath('user.phone', '+60198765432');

    expect($this->user->fresh()->name)->toBe('Aina Rahman');
});

it('changes only the fields that are sent', function () {
    $this->patchJson(ME, ['name' => 'New'], $this->headers)->assertOk()->assertJsonPath('user.phone', '+60123456789');
    $this->patchJson(ME, [], $this->headers)->assertOk()->assertJsonPath('user.name', 'New');
});

it('normalises every accepted phone form', function (string $in) {
    $this->patchJson(ME, ['phone' => $in], $this->headers)->assertOk()->assertJsonPath('user.phone', '+60123456789');
})->with(['01' => '0123456789', '601' => '60123456789', '+601' => '+60123456789', 'spaces' => '012 345 6789', 'dashes' => '012-345-6789']);

it('clears the phone with null or an empty string', function (mixed $value) {
    $this->patchJson(ME, ['phone' => $value], $this->headers)->assertOk()->assertJsonPath('user.phone', null);
    expect($this->user->fresh()->phone)->toBeNull();
})->with([null, '']);

it('validates the fields', function (array $body, string $field) {
    $this->patchJson(ME, $body, $this->headers)->assertUnprocessable()->assertJsonValidationErrors($field);
})->with([
    'blank name' => [['name' => '   '], 'name'],
    'null name' => [['name' => null], 'name'],
    'long name' => [['name' => str_repeat('a', 101)], 'name'],
    'array name' => [['name' => ['x']], 'name'],
    'landline' => [['phone' => '03-1234 5678'], 'phone'],
    'letters' => [['phone' => 'abc'], 'phone'],
    'array phone' => [['phone' => ['x']], 'phone'],
]);

it('ignores email, role and other unknown fields', function () {
    $this->patchJson(ME, ['name' => 'X', 'email' => 'evil@student.example.edu', 'role' => 'admin', 'avatar_path' => 'x'], $this->headers)->assertOk();

    $user = $this->user->fresh();
    expect($user->email)->toBe($this->user->email)->and($user->role)->toBe(Role::Student)->and($user->avatar_path)->toBeNull();
});

it('works for unverified students and other roles', function () {
    $this->patchJson(ME, ['name' => 'Typo fixed'], bearer(User::factory()->unverified()->create()))->assertOk();
    $this->patchJson(ME, ['name' => 'Chef'], bearer(userWithRole(Role::Merchant)))->assertOk();
});

it('throttles PATCH to 10 a minute per user', function () {
    foreach (range(1, 10) as $_) {
        $this->patchJson(ME, ['name' => 'X'], $this->headers)->assertOk();
    }
    $this->patchJson(ME, ['name' => 'X'], $this->headers)->assertStatus(429)->assertJsonPath('code', 'throttled');
    $this->patchJson(ME, ['name' => 'X'], bearer(User::factory()->create()))->assertOk(); // another user is unaffected
});

it('requires auth and an active account', function () {
    $this->patchJson(ME, ['name' => 'X'])->assertUnauthorized()->assertJsonPath('code', 'unauthenticated');

    $this->patchJson(ME, ['name' => 'X'], bearer(User::factory()->deactivated()->create()))
        ->assertForbidden()->assertJsonPath('code', 'account_deactivated');
});

it('shows avatar_url on login, register, verify and me, built from the request host', function () {
    $user = User::factory()->create(['avatar_path' => 'avatars/9f1c0000-0000-4000-8000-0000000000e2.jpg']);
    $url = 'http://10.0.2.2:8000/avatars/9f1c0000-0000-4000-8000-0000000000e2.jpg';

    $this->postJson('http://10.0.2.2:8000/api/v1/auth/login', ['email' => $user->email, 'password' => 'password', 'device_name' => 'x'])
        ->assertOk()->assertJsonPath('user.avatar_url', $url);
    $this->getJson('http://10.0.2.2:8000/api/v1/auth/me', bearer($user))->assertJsonPath('user.avatar_url', $url);
    $this->postJson('http://10.0.2.2:8000/api/v1/auth/email/verify', ['code' => '123456'], bearer($user))
        ->assertOk()->assertJsonPath('user.avatar_url', $url);

    $new = $this->postJson('http://10.0.2.2:8000/api/v1/auth/register', registerBody())->assertCreated();
    expect($new->json('user'))->toHaveKey('avatar_url', null);
});

it('changes the password, keeps this token, revokes the others', function () {
    $this->user->createToken('other');
    $current = $this->user->tokens()->first(); // bearer() made it first

    $this->putJson(ME.'/password', ['current_password' => 'password', 'password' => 'newpass123', 'password_confirmation' => 'newpass123'], $this->headers)
        ->assertNoContent();

    expect($this->user->tokens()->pluck('id')->all())->toBe([$current->id])
        ->and(Hash::check('newpass123', $this->user->fresh()->password))->toBeTrue();
    $this->getJson(AUTH.'/me', $this->headers)->assertOk();
});

it('changes the password for a cookie (session) login and revokes every personal token', function () {
    $this->user->createToken('other');

    $this->actingAs($this->user, 'web')
        ->putJson(ME.'/password', ['current_password' => 'password', 'password' => 'newpass123', 'password_confirmation' => 'newpass123'])
        ->assertNoContent();

    expect($this->user->tokens()->count())->toBe(0)
        ->and(Hash::check('newpass123', $this->user->fresh()->password))->toBeTrue();
});

it('answers a wrong current password as a field error', function () {
    $this->putJson(ME.'/password', ['current_password' => 'nope', 'password' => 'newpass123', 'password_confirmation' => 'newpass123'], $this->headers)
        ->assertUnprocessable()->assertJsonValidationErrors('current_password')
        ->assertJsonStructure(['message', 'errors' => ['current_password']]);
    expect(Hash::check('password', $this->user->fresh()->password))->toBeTrue();
});

it('validates the new password', function (array $body) {
    $this->putJson(ME.'/password', ['current_password' => 'password'] + $body, $this->headers)
        ->assertUnprocessable()->assertJsonValidationErrors('password');
})->with([
    'same as current' => [['password' => 'password', 'password_confirmation' => 'password']],
    'short' => [['password' => 'a1', 'password_confirmation' => 'a1']],
    'no digit' => [['password' => 'abcdefgh', 'password_confirmation' => 'abcdefgh']],
    'not confirmed' => [['password' => 'newpass123', 'password_confirmation' => 'other123']],
    'missing' => [[]],
]);

it('requires the current password', function () {
    $this->putJson(ME.'/password', ['password' => 'newpass123', 'password_confirmation' => 'newpass123'], $this->headers)
        ->assertUnprocessable()->assertJsonValidationErrors('current_password');
});

it('throttles the password change to 5 a minute', function () {
    foreach (range(1, 5) as $_) {
        $this->putJson(ME.'/password', ['current_password' => 'bad'], $this->headers)->assertUnprocessable();
    }
    $this->putJson(ME.'/password', ['current_password' => 'bad'], $this->headers)->assertStatus(429);
});

it('lets an unverified student change the password; guards it like the rest', function () {
    $body = ['current_password' => 'password', 'password' => 'newpass123', 'password_confirmation' => 'newpass123'];

    $this->putJson(ME.'/password', $body, bearer(User::factory()->unverified()->create()))->assertNoContent();
    $this->putJson(ME.'/password', $body)->assertUnauthorized();
    $this->putJson(ME.'/password', $body, bearer(User::factory()->deactivated()->create()))
        ->assertForbidden()->assertJsonPath('code', 'account_deactivated');
});
