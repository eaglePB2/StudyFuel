<?php

use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

const UUID_NAME = '9f1c0000-0000-4000-8000-0000000000e2.jpg';

/** Raw image bytes (jpeg|png|webp): left half red, right half blue; `$exif` splices a fake EXIF APP1 into a JPEG. */
function imageBytes(string $type, int $w, int $h, bool $exif = false): string
{
    $im = imagecreatetruecolor($w, $h);
    imagefill($im, 0, 0, 0xFF0000);
    imagefilledrectangle($im, intdiv($w, 2), 0, $w, $h, 0x0000FF);
    ob_start();
    match ($type) {
        'jpeg' => imagejpeg($im),
        'png' => imagepng($im),
        'webp' => imagewebp($im),
    };
    $bytes = ob_get_clean();

    if ($exif) {
        $payload = "Exif\0\0SECRET-GPS-DATA";
        $bytes = substr($bytes, 0, 2)."\xFF\xE1".pack('n', strlen($payload) + 2).$payload.substr($bytes, 2);
    }

    return $bytes;
}

function upload(object $test, string $bytes, string $name = 'a.jpg', string $host = '', ?array $headers = null)
{
    $file = UploadedFile::fake()->createWithContent($name, $bytes);

    return $test->post($host.'/api/v1/me/avatar', ['avatar' => $file], ($headers ?? $test->headers) + ['Accept' => 'application/json']);
}

function storedAvatar(User $user): string
{
    return Storage::disk('local')->get($user->fresh()->avatar_path);
}

beforeEach(function () {
    Storage::fake('local');
    $this->user = User::factory()->create();
    $this->headers = bearer($this->user);
});

it('has no avatar_url before an upload', function () {
    $this->getJson(AUTH.'/me', $this->headers)->assertJsonPath('user.avatar_url', null);
});

it('stores a 512x512 JPEG without EXIF and answers a URL on the request host', function () {
    $res = upload($this, imageBytes('jpeg', 800, 600, exif: true), host: 'http://10.0.2.2:8000')->assertOk();

    $path = $this->user->fresh()->avatar_path;
    expect($path)->toMatch('#^avatars/[0-9a-f-]{36}\.jpg$#');
    $res->assertJsonPath('user.avatar_url', 'http://10.0.2.2:8000/avatars/'.basename($path));

    $bytes = storedAvatar($this->user);
    expect($bytes)->not->toContain('Exif')->not->toContain('SECRET-GPS')
        ->and(getimagesizefromstring($bytes))->toMatchArray([0 => 512, 1 => 512, 'mime' => 'image/jpeg'])
        ->and(Storage::disk('local')->allFiles())->toBe([$path]); // the original is never stored
});

it('center-crops a non-square input', function () {
    // 400x200: left half red, right half blue. The square crop is x 100..300, so the split stays in the middle.
    upload($this, imageBytes('png', 400, 200))->assertOk();
    $im = imagecreatefromstring(storedAvatar($this->user));

    $left = imagecolorsforindex($im, imagecolorat($im, 20, 256));
    $right = imagecolorsforindex($im, imagecolorat($im, 490, 256));
    expect($left['red'])->toBeGreaterThan(200)->and($left['blue'])->toBeLessThan(60)
        ->and($right['blue'])->toBeGreaterThan(200)->and($right['red'])->toBeLessThan(60);

    upload($this, imageBytes('png', 200, 400))->assertOk(); // tall input
    expect(getimagesizefromstring(storedAvatar($this->user)))->toMatchArray([0 => 512, 1 => 512]);
});

it('accepts png and webp', function (string $type) {
    upload($this, imageBytes($type, 300, 300), "a.$type")->assertOk();
    expect(getimagesizefromstring(storedAvatar($this->user))['mime'])->toBe('image/jpeg');
})->with(['png', 'webp']);

it('checks the real mime, not the extension', function () {
    upload($this, imageBytes('png', 300, 300), 'photo.jpg')->assertOk();
    upload($this, '<?php echo 1;', 'evil.jpg')->assertUnprocessable()->assertJsonValidationErrors('avatar');
    upload($this, "GIF89a\x01\x00\x01\x00\x00\x00\x00;", 'a.png')->assertUnprocessable()->assertJsonValidationErrors('avatar');
});

it('rejects a missing file', function () {
    $this->postJson(ME.'/avatar', [], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('avatar');
});

it('rejects files over 5 MB', function () {
    $big = UploadedFile::fake()->createWithContent('big.jpg', imageBytes('jpeg', 300, 300))->size(5121);
    $ok = UploadedFile::fake()->createWithContent('ok.jpg', imageBytes('jpeg', 300, 300))->size(5120);

    $this->postJson(ME.'/avatar', ['avatar' => $big], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('avatar');
    $this->postJson(ME.'/avatar', ['avatar' => $ok], $this->headers)->assertOk();
});

it('rejects images under 128 px on either side', function (int $w, int $h) {
    upload($this, imageBytes('jpeg', $w, $h))->assertUnprocessable()->assertJsonValidationErrors('avatar');
})->with([[127, 500], [500, 127], [64, 64]]);

it('accepts exactly 128x128', function () {
    upload($this, imageBytes('jpeg', 128, 128))->assertOk();
});

it('refuses absurd pixel sizes before decoding', function () {
    // A 1-bit PNG header claiming 20000x20000: getimagesize reads it, GD never gets to allocate.
    $ihdr = pack('NN', 20000, 20000)."\x01\x00\x00\x00\x00";
    $png = "\x89PNG\r\n\x1a\n".pack('N', 13).'IHDR'.$ihdr.pack('N', crc32('IHDR'.$ihdr));

    upload($this, $png, 'bomb.png')->assertUnprocessable()->assertJsonValidationErrors('avatar');
});

it('answers 422, never 500, for an image mime GD cannot decode', function () {
    $ihdr = pack('NN', 200, 200)."\x08\x02\x00\x00\x00";
    $broken = "\x89PNG\r\n\x1a\n".pack('N', 13).'IHDR'.$ihdr.pack('N', crc32('IHDR'.$ihdr)).str_repeat("\0", 20);

    upload($this, $broken, 'broken.png')->assertUnprocessable()->assertJsonValidationErrors('avatar');
    expect(Storage::disk('local')->allFiles())->toBe([])->and($this->user->fresh()->avatar_path)->toBeNull();
});

it('gives each upload a new name and deletes the previous file after saving', function () {
    upload($this, imageBytes('jpeg', 300, 300))->assertOk();
    $first = $this->user->fresh()->avatar_path;

    upload($this, imageBytes('jpeg', 300, 300))->assertOk();
    $second = $this->user->fresh()->avatar_path;

    expect($second)->not->toBe($first);
    Storage::disk('local')->assertMissing($first);
    Storage::disk('local')->assertExists($second);
    expect(Storage::disk('local')->allFiles())->toHaveCount(1);
});

it('keeps the old photo when the new one is refused', function () {
    upload($this, imageBytes('jpeg', 300, 300));
    $first = $this->user->fresh()->avatar_path;

    upload($this, imageBytes('jpeg', 50, 50))->assertUnprocessable();
    Storage::disk('local')->assertExists($first);
    expect($this->user->fresh()->avatar_path)->toBe($first);
});

it('deletes the photo; deleting with none is a no-op', function () {
    $this->deleteJson(ME.'/avatar', [], $this->headers)->assertOk()->assertJsonPath('user.avatar_url', null);

    upload($this, imageBytes('jpeg', 300, 300));
    $path = $this->user->fresh()->avatar_path;

    $this->deleteJson(ME.'/avatar', [], $this->headers)->assertOk()->assertJsonPath('user.avatar_url', null);
    Storage::disk('local')->assertMissing($path);
    expect($this->user->fresh()->avatar_path)->toBeNull();
});

it('throttles uploads to 10 a minute', function () {
    $bytes = imageBytes('jpeg', 150, 150);
    foreach (range(1, 10) as $_) {
        upload($this, $bytes)->assertOk();
    }
    upload($this, $bytes)->assertStatus(429);
});

it('is open to unverified students, closed to guests and deactivated accounts', function () {
    $bytes = imageBytes('jpeg', 150, 150);

    upload($this, $bytes, headers: bearer(User::factory()->unverified()->create()))->assertOk();
    upload($this, $bytes, headers: [])->assertUnauthorized();
    upload($this, $bytes, headers: bearer(User::factory()->deactivated()->create()))->assertForbidden()->assertJsonPath('code', 'account_deactivated');
    $this->deleteJson(ME.'/avatar')->assertUnauthorized();
    $this->deleteJson(ME.'/avatar', [], bearer(User::factory()->deactivated()->create()))->assertForbidden();
});

it('serves a stored avatar publicly with long-lived cache headers', function () {
    Storage::disk('local')->put('avatars/'.UUID_NAME, 'JPEGBYTES');

    $res = $this->get('/avatars/'.UUID_NAME)->assertOk()->assertHeader('Content-Type', 'image/jpeg');
    expect($res->headers->get('Cache-Control'))->toContain('public')->toContain('max-age=31536000')->toContain('immutable')
        ->and($res->getContent())->toBe('JPEGBYTES');
});

it('404s for unknown, malformed and traversal names', function (string $name) {
    Storage::disk('local')->put('avatars/'.UUID_NAME, 'x');
    Storage::disk('local')->put('secret.jpg', 'x');

    $this->get('/avatars/'.$name)->assertNotFound();
})->with([
    'unknown uuid' => '11111111-1111-4111-8111-111111111111.jpg',
    'wrong extension' => '9f1c0000-0000-4000-8000-0000000000e2.png',
    'no extension' => '9f1c0000-0000-4000-8000-0000000000e2',
    'double extension' => '9f1c0000-0000-4000-8000-0000000000e2.jpg.php',
    'uppercase' => '9F1C0000-0000-4000-8000-0000000000E2.jpg',
    'not a uuid' => 'photo.jpg',
    'dotdot' => '..',
    'dotdot slash' => '../secret.jpg',
    'encoded slash' => '..%2Fsecret.jpg',
    'double encoded' => '..%252Fsecret.jpg',
    'encoded dots' => '%2e%2e%2fsecret.jpg',
    'backslash' => '..%5Csecret.jpg',
    'prefixed' => 'x/9f1c0000-0000-4000-8000-0000000000e2.jpg',
    'trailing newline' => '9f1c0000-0000-4000-8000-0000000000e2.jpg%0A',
]);
