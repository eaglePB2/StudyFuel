<?php

namespace App\Http\Requests\Profile;

use App\Services\ImageService;
use Illuminate\Foundation\Http\FormRequest;

class AvatarRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return ['avatar' => ImageService::rules('avatar', 128)];
    }
}
