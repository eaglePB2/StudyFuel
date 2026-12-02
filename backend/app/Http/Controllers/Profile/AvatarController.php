<?php

namespace App\Http\Controllers\Profile;

use App\Http\Controllers\Controller;
use App\Http\Requests\Profile\AvatarRequest;
use App\Http\Resources\UserResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class AvatarController extends Controller
{
    private const SIZE = 512;

    public function store(AvatarRequest $request): JsonResponse
    {
        $user = $request->user();
        $path = 'avatars/'.Str::uuid().'.jpg';

        Storage::disk('local')->put($path, $this->squareJpeg($request->file('avatar')->getContent()));
        $old = $user->avatar_path;
        $user->forceFill(['avatar_path' => $path])->save();
        $old && Storage::disk('local')->delete($old);

        return response()->json(['user' => new UserResource($user)]);
    }

    public function destroy(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->avatar_path) {
            Storage::disk('local')->delete($user->avatar_path);
            $user->forceFill(['avatar_path' => null])->save();
        }

        return response()->json(['user' => new UserResource($user)]);
    }

    public function show(string $file): Response
    {
        $disk = Storage::disk('local');
        abort_unless($disk->exists("avatars/$file"), 404);

        return response($disk->get("avatars/$file"), 200, [
            'Content-Type' => 'image/jpeg',
            'Cache-Control' => 'public, max-age=31536000, immutable',
        ]);
    }

    /** Upright by EXIF Orientation, center-crop to a square and re-encode: the new JPEG carries no EXIF/GPS. */
    private function squareJpeg(string $bytes): string
    {
        $src = @imagecreatefromstring($bytes);
        if (! $src) {
            throw ValidationException::withMessages(['avatar' => 'The avatar could not be read as an image.']);
        }
        $src = $this->upright($src, $bytes);

        [$w, $h] = [imagesx($src), imagesy($src)];
        $side = min($w, $h);
        $dst = imagecreatetruecolor(self::SIZE, self::SIZE);
        imagefill($dst, 0, 0, 0xFFFFFF); // transparent PNG/WebP areas become white, not black
        imagecopyresampled($dst, $src, 0, 0, intdiv($w - $side, 2), intdiv($h - $side, 2), self::SIZE, self::SIZE, $side, $side);

        ob_start();
        imagejpeg($dst, null, 85);

        return ob_get_clean();
    }

    /** Apply EXIF Orientation 2-8; anything else (non-JPEG, no tag, junk value) is left as is. */
    private function upright(\GdImage $im, string $bytes): \GdImage
    {
        $stream = fopen('php://memory', 'w+');
        fwrite($stream, $bytes);
        $exif = @exif_read_data($stream);
        fclose($stream);
        $orientation = is_array($exif) ? ($exif['Orientation'] ?? 1) : 1;

        // [flip mode, counter-clockwise degrees] per orientation value
        $steps = match ($orientation) {
            2 => [IMG_FLIP_HORIZONTAL, 0],
            3 => [null, 180],
            4 => [IMG_FLIP_VERTICAL, 0],
            5 => [IMG_FLIP_HORIZONTAL, 90],
            6 => [null, 270],
            7 => [IMG_FLIP_HORIZONTAL, 270],
            8 => [null, 90],
            default => [null, 0],
        };
        [$flip, $angle] = $steps;

        $flip && imageflip($im, $flip);

        return $angle ? (imagerotate($im, $angle, 0xFFFFFF) ?: $im) : $im;
    }
}
