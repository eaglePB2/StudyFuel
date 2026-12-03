<?php

namespace App\Http\Requests\Partner;

use Illuminate\Foundation\Http\FormRequest;

/** POST /partner/store/pause: `minutes` is required; null pauses until the stall reopens. */
class StorePauseRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return ['minutes' => ['present', 'nullable', 'integer:strict', 'in:15,30,60']];
    }
}
