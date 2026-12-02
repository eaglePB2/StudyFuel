<?php

namespace App\Http\Requests\Profile;

use Closure;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Http\UploadedFile;

class AvatarRequest extends FormRequest
{
    // shortcut: 16 MP cap keeps GD (4 bytes/pixel) under the 128M memory_limit; raise it together with the limit.
    private const MAX_SIDE = 8000;

    private const MAX_PIXELS = 16_000_000;

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'avatar' => ['bail', 'required', 'file', 'mimetypes:image/jpeg,image/png,image/webp', 'max:5120', $this->dimensions(...)],
        ];
    }

    /** Reads the header only, so a decompression bomb is refused before GD allocates anything. */
    private function dimensions(string $attribute, UploadedFile $file, Closure $fail): void
    {
        [$w, $h] = @getimagesize($file->getRealPath()) ?: [0, 0];

        if (! $w || ! $h) {
            $fail('The avatar must be a valid image.');
        } elseif ($w < 128 || $h < 128) {
            $fail('The avatar must be at least 128x128 pixels.');
        } elseif (max($w, $h) > self::MAX_SIDE || $w * $h > self::MAX_PIXELS) {
            $fail('The avatar is too large in pixels.');
        }
    }
}
