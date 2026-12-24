<?php

use App\Enums\EmailCodePurpose;
use App\Enums\Role;
use App\Http\Requests\Auth\RegisterRequest;
use App\Models\User;
use App\Services\EmailCodes;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Validator;

beforeEach(fn () => Notification::fake());

it('registers an unverified student, returns a token and emails a hashed verify code', function () {
    $res = $this->postJson(AUTH.'/register', registerBody())
        ->assertCreated()
        ->assertJsonStructure(['token', 'user' => ['id', 'name', 'email', 'phone', 'role', 'email_verified', 'created_at', 'avatar_url']])
        ->assertJsonPath('user.role', 'student')
        ->assertJsonPath('user.email_verified', false)
        ->assertJsonPath('user.phone', '+60123456789');

    expect($res->json('token'))->toBeString()->not->toBeEmpty();

    $user = User::firstWhere('email', 'aina@student.example.edu');
    $code = sentCode($user, EmailCodePurpose::Verify);
    expect($code)->toMatch('/^\d{6}$/');

    $row = DB::table('email_codes')->where('user_id', $user->id)->first();
    expect($row->purpose)->toBe('verify')
        ->and($row->code_hash)->not->toBe($code)
        ->and($row->attempts)->toBe(0);
});

it('never accepts a role from the client', function () {
    $this->postJson(AUTH.'/register', registerBody(['role' => 'admin']))
        ->assertCreated()->assertJsonPath('user.role', 'student');

    expect(User::sole()->role)->toBe(Role::Student);
});

it('accepts the issued token on /me', function () {
    $token = $this->postJson(AUTH.'/register', registerBody())->json('token');

    $this->getJson(AUTH.'/me', ['Authorization' => "Bearer $token"])->assertOk();
});

it('stores the email lowercase and accepts a mixed-case university domain', function () {
    $this->postJson(AUTH.'/register', registerBody(['email' => 'Aina@STUDENT.Example.EDU']))->assertCreated();

    expect(User::sole()->email)->toBe('aina@student.example.edu');
});

it('is reachable with a stale bearer token', function () {
    $this->postJson(AUTH.'/register', registerBody(), ['Authorization' => 'Bearer 1|stale'])->assertCreated();
});

it('rejects emails outside the allowed domains', function (string $email) {
    $this->postJson(AUTH.'/register', registerBody(['email' => $email]))
        ->assertUnprocessable()
        ->assertJsonPath('errors.email.0', 'The email must be a university email.');

    expect(User::count())->toBe(0);
})->with([
    'other domain' => 'aina@gmail.com',
    'suffix trick' => 'aina@evilstudent.example.edu',
    'suffix trick, longer' => 'aina@xstudent.example.edu.evil.com',
    'parent of an allowed domain' => 'aina@example.edu',
    'domain as local part' => 'student.example.edu@gmail.com',
]);

it('accepts the allowed domain and any subdomain of it', function (string $email) {
    config(['studyfuel.allowed_student_email_domains' => ['utm.my']]);

    $this->postJson(AUTH.'/register', registerBody(['email' => $email]))->assertCreated();
})->with(['exact' => 'aina@utm.my', 'subdomain' => 'aina@graduate.utm.my', 'deep subdomain' => 'aina@a.b.UTM.my']);

it('does not treat a lookalike as a subdomain', function (string $email) {
    config(['studyfuel.allowed_student_email_domains' => ['utm.my']]);

    $this->postJson(AUTH.'/register', registerBody(['email' => $email]))->assertUnprocessable()->assertJsonValidationErrors('email');
})->with(['no dot before' => 'aina@evilutm.my', 'domain as prefix' => 'aina@utm.my.evil.com', 'other tld' => 'aina@graduate.utm.com']);

/** The email rule rejects some odd domains first, so run only the university rule to pin its own normalisation. */
function universityRulePasses(string $email): bool
{
    $rule = collect((new RegisterRequest)->rules()['email'])->last();

    return Validator::make(['email' => $email], ['email' => [$rule]])->passes();
}

it('ignores a trailing dot and case in the email domain', function () {
    config(['studyfuel.allowed_student_email_domains' => ['utm.my']]);

    expect(universityRulePasses('aina@UTM.my.'))->toBeTrue()
        ->and(universityRulePasses('aina@evilutm.my.'))->toBeFalse();
});

it('skips an empty configured entry instead of matching every domain ending in a dot', function () {
    config(['studyfuel.allowed_student_email_domains' => ['']]);

    expect(universityRulePasses('aina@x.'))->toBeFalse()->and(universityRulePasses('aina@utm.my'))->toBeFalse()
        ->and(universityRulePasses('no-at-sign'))->toBeFalse()->and(universityRulePasses('aina@'))->toBeFalse(); // domain '' must not equal the empty entry
});

it('rejects every email when no domain is configured', function () {
    config(['studyfuel.allowed_student_email_domains' => []]);

    $this->postJson(AUTH.'/register', registerBody())->assertUnprocessable()->assertJsonValidationErrors('email');
});

it('rejects a duplicate email', function () {
    User::factory()->create(['email' => 'aina@student.example.edu']);

    $this->postJson(AUTH.'/register', registerBody())->assertUnprocessable()->assertJsonValidationErrors('email');
});

it('answers a duplicate email that slips past validation (a concurrent register) with the same 422', function () {
    // The "other request" commits its row between our validation and our insert: the unique index is what catches it.
    $raced = false;
    User::creating(function () use (&$raced) {
        if (! $raced) {
            $raced = true;
            User::factory()->create(['email' => 'aina@student.example.edu']);
        }
    });

    $this->postJson(AUTH.'/register', registerBody())
        ->assertUnprocessable()
        ->assertExactJson(['message' => 'The email has already been taken.', 'errors' => ['email' => ['The email has already been taken.']]]);
});

it('normalises Malaysian mobile numbers to +601…', function (string $input, string $expected) {
    $this->postJson(AUTH.'/register', registerBody(['phone' => $input]))
        ->assertCreated()->assertJsonPath('user.phone', $expected);
})->with([
    ['0123456789', '+60123456789'],
    ['012-345 6789', '+60123456789'],
    ['01112345678', '+601112345678'],
    ['60123456789', '+60123456789'],
    ['+60 12-345 6789', '+60123456789'],
]);

it('rejects phones that are not Malaysian mobiles', function (string $input) {
    $this->postJson(AUTH.'/register', registerBody(['phone' => $input]))
        ->assertUnprocessable()->assertJsonValidationErrors('phone');
})->with(['landline' => '03-1234 5678', 'too short' => '012345', 'foreign' => '+6591234567', 'letters' => '01234abcde']);

it('enforces the password rule', function (string $password) {
    $this->postJson(AUTH.'/register', registerBody(['password' => $password, 'password_confirmation' => $password]))
        ->assertUnprocessable()->assertJsonValidationErrors('password');
})->with(['too short' => 'abc1234', 'no number' => 'abcdefgh', 'no letter' => '12345678']);

it('requires the password to be confirmed', function () {
    $this->postJson(AUTH.'/register', registerBody(['password_confirmation' => 'different1']))
        ->assertUnprocessable()->assertJsonValidationErrors('password');
});

it('validates name and device_name', function () {
    $this->postJson(AUTH.'/register', registerBody(['name' => str_repeat('a', 101)]))->assertJsonValidationErrors('name');
    $this->postJson(AUTH.'/register', registerBody(['device_name' => null]))->assertJsonValidationErrors('device_name');
    $this->postJson(AUTH.'/register', [])->assertUnprocessable()
        ->assertJsonValidationErrors(['name', 'email', 'phone', 'password', 'device_name']);
});

it('leaves no half-registered account when sending the code fails', function () {
    $this->mock(EmailCodes::class, fn ($m) => $m->shouldReceive('send')->andThrow(new RuntimeException('smtp down')));

    $this->postJson(AUTH.'/register', registerBody())->assertServerError();

    expect(User::count())->toBe(0);
});

it('rejects a non-string email on register with 422', function () {
    $this->postJson(AUTH.'/register', registerBody(['email' => ['a@b.c']]))->assertUnprocessable()->assertJsonValidationErrors('email');
});
