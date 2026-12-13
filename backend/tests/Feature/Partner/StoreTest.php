<?php

use App\Enums\Role;
use App\Models\MerchantHour;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

const STORE = '/api/v1/partner/store';
const STORE_ENDPOINTS = [
    'show' => ['GET', STORE],
    'patch' => ['PATCH', STORE],
    'hours' => ['PUT', STORE.'/hours'],
    'image' => ['POST', STORE.'/image'],
    'image delete' => ['DELETE', STORE.'/image'],
    'pause' => ['POST', STORE.'/pause'],
    'resume' => ['DELETE', STORE.'/pause'],
];

function hoursRow(array $o = []): array
{
    return $o + ['weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => null, 'break_ends_at' => null];
}

function uploadStoreImage(object $test, string $bytes = '', string $name = 'a.jpg')
{
    $file = UploadedFile::fake()->createWithContent($name, $bytes ?: imageBytes('jpeg', 900, 600));

    return $test->post(STORE.'/image', ['image' => $file], $test->headers + ['Accept' => 'application/json']);
}

beforeEach(function () {
    Storage::fake('local');
    freezeAt('10:00:00'); // Monday
    $this->shop = mkShop(['name' => 'Kopi Corner (demo)']);
    $this->headers = bearer($this->shop->user);
});

describe('access', function () {
    it('rejects calls without a token', function (string $method, string $uri) {
        $this->json($method, $uri)->assertUnauthorized();
    })->with(STORE_ENDPOINTS);

    it('rejects students and admins', function (string $method, string $uri, Role $role) {
        $this->json($method, $uri, [], bearer(userWithRole($role)))->assertForbidden()->assertJsonPath('code', 'forbidden');
    })->with(STORE_ENDPOINTS)->with([Role::Student, Role::Admin]);

    it('rejects a merchant account without a shop', function (string $method, string $uri) {
        $this->json($method, $uri, [], bearer(userWithRole(Role::Merchant)))->assertForbidden()->assertJsonPath('code', 'forbidden');
    })->with(STORE_ENDPOINTS);

    it('declares the contract throttles', function () {
        $routes = collect(app('router')->getRoutes()->getRoutes());
        $middleware = fn (string $method, string $uri) => $routes
            ->first(fn ($r) => $r->uri() === $uri && in_array($method, $r->methods()))->gatherMiddleware();

        expect($middleware('PATCH', 'api/v1/partner/store'))->toContain('throttle:partner-store-write')
            ->and($middleware('PUT', 'api/v1/partner/store/hours'))->toContain('throttle:partner-store-write')
            ->and($middleware('POST', 'api/v1/partner/store/pause'))->toContain('throttle:partner-store-write')
            ->and($middleware('POST', 'api/v1/partner/store/image'))->toContain('throttle:partner-store-image');
    });
});

describe('GET /partner/store', function () {
    it('returns the Store shape of the caller own shop only', function () {
        mkShop(); // another shop
        MerchantHour::factory()->create(['merchant_id' => $this->shop->id, 'weekday' => 3]);
        MerchantHour::factory()->create(['merchant_id' => $this->shop->id, 'weekday' => 1]);

        $this->getJson(STORE, $this->headers)->assertOk()->assertExactJson(['data' => [
            'id' => $this->shop->id, 'name' => 'Kopi Corner (demo)', 'description' => $this->shop->description,
            'address' => $this->shop->address, 'phone' => $this->shop->phone, 'email' => $this->shop->email,
            'image_url' => null, 'is_active' => true, 'admin_hidden' => null, 'is_open_now' => true,
            'pause' => ['paused' => false, 'paused_until' => null], 'slot_capacity' => 10,
            'hours' => [
                ['weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => null, 'break_ends_at' => null],
                ['weekday' => 3, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => null, 'break_ends_at' => null],
            ],
        ]]);
    });

    it('shows an inactive shop as is_active false', function () {
        $shop = mkShop(['is_active' => false]);

        $this->getJson(STORE, bearer($shop->user))->assertOk()->assertJsonPath('data.is_active', false);
    });
});

describe('PATCH /partner/store', function () {
    it('updates any subset and trims', function () {
        $this->patchJson(STORE, ['name' => '  New Name  ', 'phone' => ' +60 3-1234 5678 '], $this->headers)
            ->assertOk()->assertJsonPath('data.name', 'New Name')->assertJsonPath('data.phone', '+60 3-1234 5678');

        expect($this->shop->fresh())->name->toBe('New Name')->email->toBe($this->shop->email);
    });

    it('turns empty nullable fields into null', function () {
        $this->patchJson(STORE, ['description' => '  ', 'address' => '', 'phone' => '', 'email' => null], $this->headers)->assertOk();

        expect($this->shop->fresh())->description->toBeNull()->address->toBeNull()->phone->toBeNull()->email->toBeNull();
    });

    it('checks field boundaries', function (string $field, mixed $value, bool $ok) {
        $res = $this->patchJson(STORE, [$field => $value], $this->headers);

        $ok ? $res->assertOk() : $res->assertUnprocessable()->assertJsonValidationErrors($field);
    })->with([
        'name 1' => ['name', 'a', false],
        'name 2' => ['name', 'ab', true],
        'name 80' => ['name', str_repeat('n', 80), true],
        'name 81' => ['name', str_repeat('n', 81), false],
        'name blank' => ['name', '   ', false],
        'name null' => ['name', null, false],
        'description 500' => ['description', str_repeat('d', 500), true],
        'description 501' => ['description', str_repeat('d', 501), false],
        'address 200' => ['address', str_repeat('a', 200), true],
        'address 201' => ['address', str_repeat('a', 201), false],
        'phone 7' => ['phone', '03-12345', true],
        'phone 6' => ['phone', '03-123', false],
        'phone 20' => ['phone', '+'.str_repeat('1', 19), true],
        'phone 21' => ['phone', '+'.str_repeat('1', 20), false],
        'phone letters' => ['phone', '03-1234 abcd', false],
        'phone inner plus' => ['phone', '03+12345678', false],
        'phone brackets' => ['phone', '(03) 12345678', false],
        'email ok' => ['email', 'a@b.test', true],
        'email bad' => ['email', 'not-an-email', false],
        'email 120' => ['email', str_repeat('e', 60).'@'.str_repeat('d', 54).'.test', true],
        'email 121' => ['email', str_repeat('e', 60).'@'.str_repeat('d', 55).'.test', false],
    ]);

    it('answers 422 and not 500 for non-string values', function (string $field, mixed $value) {
        $this->patchJson(STORE, [$field => $value], $this->headers)->assertUnprocessable()->assertJsonValidationErrors($field);
    })->with(['name', 'description', 'address', 'phone', 'email'])->with([[['x']], [12345678], [true]]);

    it('rejects a name used by another shop, case-insensitively, but allows the own name', function () {
        mkShop(['name' => 'Rice Bowl (demo)']);

        $this->patchJson(STORE, ['name' => 'rice BOWL (demo)'], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('name');
        $this->patchJson(STORE, ['name' => 'kopi corner (demo)'], $this->headers)->assertOk()->assertJsonPath('data.name', 'kopi corner (demo)');
    });

    it('ignores fields it does not own', function () {
        $other = mkShop();
        $this->patchJson(STORE, [
            'is_active' => false, 'paused_at' => now()->toDateTimeString(), 'paused_until' => null,
            'user_id' => $other->user_id, 'image_path' => 'foods/x.jpg', 'id' => 999, 'name' => 'Kept Going',
        ], $this->headers)->assertOk()->assertJsonPath('data.is_active', true);

        expect($this->shop->fresh())->is_active->toBeTrue()->paused_at->toBeNull()->image_path->toBeNull()
            ->user_id->toBe($this->shop->user_id)->name->toBe('Kept Going');
    });
});

describe('PUT /partner/store/hours', function () {
    it('replaces the whole week and answers the Store', function () {
        MerchantHour::factory()->create(['merchant_id' => $this->shop->id, 'weekday' => 2]);
        $other = mkOpenShop();

        $this->putJson(STORE.'/hours', ['hours' => [
            hoursRow(['weekday' => 3, 'break_starts_at' => '12:00', 'break_ends_at' => '13:00']),
            hoursRow(['weekday' => 1]),
        ]], $this->headers)->assertOk()->assertJsonPath('data.hours', [
            ['weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => null, 'break_ends_at' => null],
            ['weekday' => 3, 'opens_at' => '08:00', 'closes_at' => '17:00', 'break_starts_at' => '12:00', 'break_ends_at' => '13:00'],
        ])->assertJsonPath('data.is_open_now', true);

        expect($this->shop->hours()->pluck('weekday')->all())->toBe([1, 3])
            ->and($other->hours()->count())->toBe(7);
    });

    it('accepts [] as closed every day and at most seven rows', function () {
        MerchantHour::factory()->create(['merchant_id' => $this->shop->id, 'weekday' => 1]);

        $this->putJson(STORE.'/hours', ['hours' => []], $this->headers)->assertOk()
            ->assertJsonPath('data.hours', [])->assertJsonPath('data.is_open_now', false);
        expect($this->shop->hours()->count())->toBe(0);

        $week = array_map(fn ($d) => hoursRow(['weekday' => $d]), range(1, 7));
        $this->putJson(STORE.'/hours', ['hours' => $week], $this->headers)->assertOk();
        $this->putJson(STORE.'/hours', ['hours' => [...$week, hoursRow(['weekday' => 1])]], $this->headers)
            ->assertUnprocessable()->assertJsonValidationErrors('hours');
    });

    it('requires the hours key as an array', function (array $body) {
        $this->putJson(STORE.'/hours', $body, $this->headers)->assertUnprocessable()->assertJsonValidationErrors('hours');
    })->with([[[]], [['hours' => 'x']], [['hours' => null]]]);

    it('keys each error as hours.N.field', function (array $row, string $key) {
        $this->putJson(STORE.'/hours', ['hours' => [hoursRow(['weekday' => 2]), $row]], $this->headers)
            ->assertUnprocessable()->assertJsonValidationErrors($key);
    })->with([
        'weekday 0' => [hoursRow(['weekday' => 0]), 'hours.1.weekday'],
        'weekday 8' => [hoursRow(['weekday' => 8]), 'hours.1.weekday'],
        'weekday string' => [hoursRow(['weekday' => '3']), 'hours.1.weekday'],
        'weekday duplicate' => [hoursRow(['weekday' => 2]), 'hours.1.weekday'],
        'weekday missing' => [['opens_at' => '08:00', 'closes_at' => '17:00'], 'hours.1.weekday'],
        'opens format' => [hoursRow(['weekday' => 3, 'opens_at' => '8:00']), 'hours.1.opens_at'],
        'opens 24:00' => [hoursRow(['weekday' => 3, 'opens_at' => '24:00']), 'hours.1.opens_at'],
        'opens seconds' => [hoursRow(['weekday' => 3, 'opens_at' => '08:00:00']), 'hours.1.opens_at'],
        'opens non-string' => [hoursRow(['weekday' => 3, 'opens_at' => 800]), 'hours.1.opens_at'],
        'opens missing' => [['weekday' => 3, 'closes_at' => '17:00'], 'hours.1.opens_at'],
        'closes missing' => [['weekday' => 3, 'opens_at' => '08:00'], 'hours.1.closes_at'],
        'closes format' => [hoursRow(['weekday' => 3, 'closes_at' => '5pm']), 'hours.1.closes_at'],
        'opens = closes' => [hoursRow(['weekday' => 3, 'opens_at' => '17:00']), 'hours.1.closes_at'],
        'opens > closes' => [hoursRow(['weekday' => 3, 'opens_at' => '18:00']), 'hours.1.closes_at'],
        'break start only' => [hoursRow(['weekday' => 3, 'break_starts_at' => '12:00']), 'hours.1.break_ends_at'],
        'break end only' => [hoursRow(['weekday' => 3, 'break_ends_at' => '13:00']), 'hours.1.break_starts_at'],
        'break format' => [hoursRow(['weekday' => 3, 'break_starts_at' => 'noon', 'break_ends_at' => '13:00']), 'hours.1.break_starts_at'],
        'break start = opens' => [hoursRow(['weekday' => 3, 'break_starts_at' => '08:00', 'break_ends_at' => '09:00']), 'hours.1.break_starts_at'],
        'break start < opens' => [hoursRow(['weekday' => 3, 'break_starts_at' => '07:00', 'break_ends_at' => '09:00']), 'hours.1.break_starts_at'],
        'break end = start' => [hoursRow(['weekday' => 3, 'break_starts_at' => '12:00', 'break_ends_at' => '12:00']), 'hours.1.break_ends_at'],
        'break end < start' => [hoursRow(['weekday' => 3, 'break_starts_at' => '13:00', 'break_ends_at' => '12:00']), 'hours.1.break_ends_at'],
        'break end = closes' => [hoursRow(['weekday' => 3, 'break_starts_at' => '12:00', 'break_ends_at' => '17:00']), 'hours.1.break_ends_at'],
        'break end > closes' => [hoursRow(['weekday' => 3, 'break_starts_at' => '12:00', 'break_ends_at' => '18:00']), 'hours.1.break_ends_at'],
    ]);

    it('rejects a non-array row and changes nothing on any error', function () {
        MerchantHour::factory()->create(['merchant_id' => $this->shop->id, 'weekday' => 5]);

        $this->putJson(STORE.'/hours', ['hours' => [hoursRow(), 'x']], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('hours.1');
        $this->putJson(STORE.'/hours', ['hours' => [hoursRow(), hoursRow(['weekday' => 2, 'opens_at' => '18:00'])]], $this->headers)->assertUnprocessable();

        expect($this->shop->hours()->pluck('weekday')->all())->toBe([5]);
    });
});

describe('store image', function () {
    it('stores an 800x800 JPEG as merchants/{uuid}.jpg and answers the Store', function () {
        $res = uploadStoreImage($this)->assertOk();

        $path = $this->shop->fresh()->image_path;
        expect($path)->toMatch('#^merchants/[0-9a-f-]{36}\.jpg$#')
            ->and(getimagesizefromstring(Storage::disk('local')->get($path)))->toMatchArray([0 => 800, 1 => 800, 'mime' => 'image/jpeg']);
        $res->assertJsonPath('data.image_url', url('/media/'.$path))->assertJsonPath('data.id', $this->shop->id);
    });

    it('deletes the old file after the new one is saved', function () {
        uploadStoreImage($this)->assertOk();
        $old = $this->shop->fresh()->image_path;
        uploadStoreImage($this)->assertOk();

        $new = $this->shop->fresh()->image_path;
        expect($new)->not->toBe($old)->and(Storage::disk('local')->allFiles())->toBe([$new]);
    });

    it('keeps the old image when the upload is invalid', function () {
        uploadStoreImage($this)->assertOk();
        $old = $this->shop->fresh()->image_path;

        uploadStoreImage($this, '<?php echo 1;', 'evil.jpg')->assertUnprocessable()->assertJsonValidationErrors('image');
        uploadStoreImage($this, imageBytes('jpeg', 255, 400))->assertUnprocessable();
        $this->postJson(STORE.'/image', [], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('image');

        expect($this->shop->fresh()->image_path)->toBe($old);
    });

    it('deletes the image and the file, and is a no-op without one', function () {
        $this->deleteJson(STORE.'/image', [], $this->headers)->assertOk()->assertJsonPath('data.image_url', null);

        uploadStoreImage($this)->assertOk();
        $this->deleteJson(STORE.'/image', [], $this->headers)->assertOk()->assertJsonPath('data.image_url', null);

        expect($this->shop->fresh()->image_path)->toBeNull()->and(Storage::disk('local')->allFiles())->toBe([]);
    });

    it('is served at /media/merchants and other dirs stay 404', function () {
        $url = uploadStoreImage($this)->json('data.image_url');
        expect(getimagesizefromstring($this->get(parse_url($url, PHP_URL_PATH))->assertOk()->getContent())[0])->toBe(800);

        Storage::disk('local')->put('avatars/'.MEDIA_NAME, 'x');
        $this->get('/media/avatars/'.MEDIA_NAME)->assertNotFound();
        $this->get('/media/other/'.MEDIA_NAME)->assertNotFound();
        $this->get('/media/merchants/'.MEDIA_NAME)->assertNotFound(); // allowed dir, missing file
    });
});

describe('pause', function () {
    it('pauses for 15, 30 or 60 minutes and answers the Store', function (int $minutes) {
        $this->postJson(STORE.'/pause', ['minutes' => $minutes], $this->headers)->assertOk()
            ->assertJsonPath('data.pause', ['paused' => true, 'paused_until' => now()->addMinutes($minutes)->setTimezone('Asia/Kuala_Lumpur')->toIso8601String()]);

        expect($this->shop->fresh()->isPaused())->toBeTrue();
    })->with([15, 30, 60]);

    it('pauses until reopened with null', function () {
        MerchantHour::factory()->create(['merchant_id' => $this->shop->id, 'weekday' => 1]);

        $this->postJson(STORE.'/pause', ['minutes' => null], $this->headers)->assertOk()
            ->assertJsonPath('data.pause', ['paused' => true, 'paused_until' => null])
            ->assertJsonPath('data.is_open_now', false);

        $this->travel(30)->days();
        expect($this->shop->fresh()->isPaused())->toBeTrue();
    });

    it('replaces an existing pause', function () {
        $this->postJson(STORE.'/pause', ['minutes' => null], $this->headers)->assertOk();
        $this->postJson(STORE.'/pause', ['minutes' => 15], $this->headers)->assertOk()->assertJsonPath('data.pause.paused', true);
        expect($this->shop->fresh()->paused_until)->not->toBeNull();

        $this->postJson(STORE.'/pause', ['minutes' => 60], $this->headers)->assertOk();
        expect($this->shop->fresh()->paused_until->equalTo(now()->addHour()))->toBeTrue();
    });

    it('stops counting by itself once the timed pause runs out', function () {
        MerchantHour::factory()->create(['merchant_id' => $this->shop->id, 'weekday' => 1]);
        $this->postJson(STORE.'/pause', ['minutes' => 15], $this->headers)->assertOk();

        $this->travel(14)->minutes();
        $this->getJson(STORE, $this->headers)->assertJsonPath('data.pause.paused', true)->assertJsonPath('data.is_open_now', false);

        $this->travel(2)->minutes();
        $this->getJson(STORE, $this->headers)->assertJsonPath('data.pause', ['paused' => false, 'paused_until' => null])
            ->assertJsonPath('data.is_open_now', true);
    });

    it('rejects other minutes, an empty string and a missing key', function (array $body) {
        $this->postJson(STORE.'/pause', $body, $this->headers)->assertUnprocessable()->assertJsonValidationErrors('minutes');
        expect($this->shop->fresh()->paused_at)->toBeNull();
    })->with([[[]], [['minutes' => 0]], [['minutes' => 10]], [['minutes' => 120]], [['minutes' => '30']], [['minutes' => 'x']], [['minutes' => '']], [['minutes' => [15]]], [['minutes' => true]]]);

    it('resumes, and resuming when not paused is a no-op 200', function () {
        $this->deleteJson(STORE.'/pause', [], $this->headers)->assertOk()->assertJsonPath('data.pause.paused', false);

        $this->postJson(STORE.'/pause', ['minutes' => 30], $this->headers)->assertOk();
        $this->deleteJson(STORE.'/pause', [], $this->headers)->assertOk()->assertJsonPath('data.pause', ['paused' => false, 'paused_until' => null]);

        expect($this->shop->fresh())->paused_at->toBeNull()->paused_until->toBeNull();
    });
});
