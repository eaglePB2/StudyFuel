<?php

use App\Models\Food;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

const MEDIA_NAME = '9f1c0000-0000-4000-8000-0000000000e2.jpg';

function uploadFoodImage(object $test, int $foodId, string $bytes, string $name = 'a.jpg', ?array $headers = null)
{
    $file = UploadedFile::fake()->createWithContent($name, $bytes);

    return $test->post(MENU."/$foodId/image", ['image' => $file], ($headers ?? $test->headers) + ['Accept' => 'application/json']);
}

/** Nearest named colour at the centre of each quadrant of the stored 800x800 image: [TL, TR, BL, BR]. */
function foodQuadrants(string $bytes): array
{
    $im = imagecreatefromstring($bytes);
    $names = ['RED' => RED, 'GREEN' => GREEN, 'BLUE' => BLUE, 'YELLOW' => YELLOW];

    return array_map(function ($at) use ($im, $names) {
        $c = imagecolorsforindex($im, imagecolorat($im, ...$at));
        foreach ($names as $name => [$r, $g, $b]) {
            if (abs($c['red'] - $r) < 60 && abs($c['green'] - $g) < 60 && abs($c['blue'] - $b) < 60) {
                return $name;
            }
        }

        return 'OTHER';
    }, [[200, 200], [600, 200], [200, 600], [600, 600]]);
}

beforeEach(function () {
    Storage::fake('local');
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
    $this->food = mkFood($this->shop);
});

it('stores an 800x800 JPEG without EXIF and answers a URL on the request host', function () {
    $res = uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 900, 600, exif: true))->assertOk();

    $path = $this->food->fresh()->image_path;
    expect($path)->toMatch('#^foods/[0-9a-f-]{36}\.jpg$#');
    $res->assertJsonPath('data.image_url', url('/media/'.$path))->assertJsonPath('data.id', $this->food->id);

    $bytes = Storage::disk('local')->get($path);
    expect($bytes)->not->toContain('Exif')->not->toContain('SECRET-GPS')
        ->and(getimagesizefromstring($bytes))->toMatchArray([0 => 800, 1 => 800, 'mime' => 'image/jpeg'])
        ->and(Storage::disk('local')->allFiles())->toBe([$path]);
});

it('turns a JPEG upright by its EXIF Orientation', function () {
    uploadFoodImage($this, $this->food->id, quadrantBytes('jpeg', 6, 2))->assertOk();

    expect(foodQuadrants(Storage::disk('local')->get($this->food->fresh()->image_path)))->toBe(['BLUE', 'RED', 'YELLOW', 'GREEN']);
});

it('accepts png and webp but checks the real mime', function () {
    uploadFoodImage($this, $this->food->id, imageBytes('png', 300, 300), 'a.png')->assertOk();
    uploadFoodImage($this, $this->food->id, imageBytes('webp', 300, 300), 'a.webp')->assertOk();
    uploadFoodImage($this, $this->food->id, '<?php echo 1;', 'evil.jpg')->assertUnprocessable()->assertJsonValidationErrors('image');
});

it('requires the image field', function () {
    $this->postJson(MENU.'/'.$this->food->id.'/image', [], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('image');
});

it('rejects images under 256 px and accepts 256', function () {
    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 255, 400))->assertUnprocessable()->assertJsonValidationErrors('image');
    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 400, 255))->assertUnprocessable();
    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 256, 256))->assertOk();
});

it('rejects files over 5 MB and absurd pixel sizes', function () {
    $big = UploadedFile::fake()->createWithContent('big.jpg', imageBytes('jpeg', 300, 300))->size(5121);
    $this->postJson(MENU.'/'.$this->food->id.'/image', ['image' => $big], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('image');

    $ihdr = pack('NN', 20000, 20000)."\x01\x00\x00\x00\x00";
    $png = "\x89PNG\r\n\x1a\n".pack('N', 13).'IHDR'.$ihdr.pack('N', crc32('IHDR'.$ihdr));
    uploadFoodImage($this, $this->food->id, $png, 'bomb.png')->assertUnprocessable()->assertJsonValidationErrors('image');
    expect(Storage::disk('local')->allFiles())->toBe([]);
});

it('replaces the image and deletes the old file after saving', function () {
    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 300, 300))->assertOk();
    $first = $this->food->fresh()->image_path;

    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 300, 300))->assertOk();
    $second = $this->food->fresh()->image_path;

    expect($second)->not->toBe($first);
    Storage::disk('local')->assertMissing($first);
    Storage::disk('local')->assertExists($second);
    expect(Storage::disk('local')->allFiles())->toHaveCount(1);
});

it('keeps the old image when the new one is refused', function () {
    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 300, 300));
    $first = $this->food->fresh()->image_path;

    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 50, 50))->assertUnprocessable();
    expect($this->food->fresh()->image_path)->toBe($first);
    Storage::disk('local')->assertExists($first);
});

it('deletes the image; deleting with none is a 200 no-op', function () {
    $this->deleteJson(MENU.'/'.$this->food->id.'/image', [], $this->headers)->assertOk()->assertJsonPath('data.image_url', null);

    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 300, 300));
    $path = $this->food->fresh()->image_path;

    $this->deleteJson(MENU.'/'.$this->food->id.'/image', [], $this->headers)->assertOk()->assertJsonPath('data.image_url', null);
    Storage::disk('local')->assertMissing($path);
    expect($this->food->fresh()->image_path)->toBeNull();
});

it('removes the image file when the food is deleted', function () {
    uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 300, 300));
    $path = $this->food->fresh()->image_path;

    $this->deleteJson(MENU.'/'.$this->food->id, [], $this->headers)->assertNoContent();
    Storage::disk('local')->assertMissing($path);
    expect(Food::withTrashed()->find($this->food->id)->image_path)->toBeNull();
});

it('throttles uploads to 20 a minute, apart from the write bucket', function () {
    $bytes = imageBytes('jpeg', 260, 260);
    foreach (range(1, 20) as $_) {
        uploadFoodImage($this, $this->food->id, $bytes)->assertOk();
    }
    uploadFoodImage($this, $this->food->id, $bytes)->assertStatus(429);

    $this->patchJson(MENU.'/'.$this->food->id, ['stock' => 1], $this->headers)->assertOk();
    $this->deleteJson(MENU.'/'.$this->food->id.'/image', [], $this->headers)->assertOk(); // unthrottled
});

describe('GET /media', function () {
    it('serves a stored food image publicly with long-lived cache headers', function () {
        Storage::disk('local')->put('foods/'.MEDIA_NAME, 'JPEGBYTES');

        $res = $this->get('/media/foods/'.MEDIA_NAME)->assertOk()->assertHeader('Content-Type', 'image/jpeg');
        expect($res->headers->get('Cache-Control'))->toContain('public')->toContain('max-age=31536000')->toContain('immutable')
            ->and($res->getContent())->toBe('JPEGBYTES');
    });

    it('serves what an upload stored, at the URL the API gave', function () {
        $url = uploadFoodImage($this, $this->food->id, imageBytes('jpeg', 300, 300))->json('data.image_url');

        expect(getimagesizefromstring($this->get(parse_url($url, PHP_URL_PATH))->assertOk()->getContent())[0])->toBe(800);
    });

    it('404s for other dirs, traversal, bad names and missing files', function (string $path) {
        Storage::disk('local')->put('foods/'.MEDIA_NAME, 'x');
        Storage::disk('local')->put('avatars/'.MEDIA_NAME, 'x');
        Storage::disk('local')->put('merchants/'.MEDIA_NAME, 'x');
        Storage::disk('local')->put('secret.jpg', 'x');

        $this->get($path)->assertNotFound();
    })->with([
        'avatars dir' => '/media/avatars/'.MEDIA_NAME,
        'merchants dir' => '/media/merchants/'.MEDIA_NAME,
        'unknown dir' => '/media/other/'.MEDIA_NAME,
        'traversal dir' => '/media/../'.MEDIA_NAME,
        'encoded traversal dir' => '/media/..%2Ffoods/'.MEDIA_NAME,
        'encoded slash' => '/media/foods/..%2Fsecret.jpg',
        'dotdot slash' => '/media/foods/../secret.jpg',
        'double encoded' => '/media/foods/..%252Fsecret.jpg',
        'backslash' => '/media/foods/..%5Csecret.jpg',
        'missing uuid' => '/media/foods/11111111-1111-4111-8111-111111111111.jpg',
        'not a uuid' => '/media/foods/photo.jpg',
        'wrong extension' => '/media/foods/9f1c0000-0000-4000-8000-0000000000e2.png',
        'double extension' => '/media/foods/'.MEDIA_NAME.'.php',
        'uppercase' => '/media/foods/9F1C0000-0000-4000-8000-0000000000E2.jpg',
        'trailing newline' => '/media/foods/'.MEDIA_NAME.'%0A',
        'no file' => '/media/foods/',
        'dir only' => '/media/foods',
    ]);
});
