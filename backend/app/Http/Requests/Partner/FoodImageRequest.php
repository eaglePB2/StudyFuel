<?php

namespace App\Http\Requests\Partner;

use App\Services\ImageService;
use Illuminate\Foundation\Http\FormRequest;

class FoodImageRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return ['image' => ImageService::rules('image', 256)];
    }
}
