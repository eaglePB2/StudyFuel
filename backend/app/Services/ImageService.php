<?php

namespace App\Services;

use Closure;
use Illuminate\Http\UploadedFile;
use Illuminate\Validation\ValidationException;

/** Upload validation and the square-JPEG pipeline shared by avatars and food images. */
final class ImageService
{
    // shortcut: 16 MP cap keeps GD (4 bytes/pixel) under the 128M memory_limit; raise it together with the limit.
    private const MAX_SIDE = 8000;

    private const MAX_PIXELS = 16_000_000;

    /** @return list<mixed> Validation rules for an upload field called `$label` (used in messages). */
    public static function rules(string $label, int $min): array
    {
        return ['bail', 'required', 'file', 'mimetypes:image/jpeg,image/png,image/webp', 'max:5120',
            fn (string $attribute, UploadedFile $file, Closure $fail) => self::checkDimensions($label, $min, $file, $fail)];
    }

    /** Reads the header only, so a decompression bomb is refused before GD allocates anything. */
    private static function checkDimensions(string $label, int $min, UploadedFile $file, Closure $fail): void
    {
        [$w, $h] = @getimagesize($file->getRealPath()) ?: [0, 0];

        if (! $w || ! $h) {
            $fail("The $label must be a valid image.");
        } elseif ($w < $min || $h < $min) {
            $fail("The $label must be at least {$min}x{$min} pixels.");
        } elseif (max($w, $h) > self::MAX_SIDE || $w * $h > self::MAX_PIXELS) {
            $fail("The $label is too large in pixels.");
        }
    }

    /** Upright by EXIF Orientation, center-crop to a `$size` square and re-encode: the new JPEG carries no EXIF/GPS. */
    public static function squareJpeg(string $bytes, int $size, string $field): string
    {
        $src = @imagecreatefromstring($bytes);
        if (! $src) {
            throw ValidationException::withMessages([$field => "The $field could not be read as an image."]);
        }
        $src = self::upright($src, $bytes);

        [$w, $h] = [imagesx($src), imagesy($src)];
        $side = min($w, $h);
        $dst = imagecreatetruecolor($size, $size);
        imagefill($dst, 0, 0, 0xFFFFFF); // transparent PNG/WebP areas become white, not black
        imagecopyresampled($dst, $src, 0, 0, intdiv($w - $side, 2), intdiv($h - $side, 2), $size, $size, $side, $side);

        ob_start();
        imagejpeg($dst, null, 85);

        return ob_get_clean();
    }

    /** Apply EXIF Orientation 2-8; anything else (non-JPEG, no tag, junk value) is left as is. */
    private static function upright(\GdImage $im, string $bytes): \GdImage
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
