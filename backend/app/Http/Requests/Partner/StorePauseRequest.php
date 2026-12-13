<?php

namespace App\Http\Requests\Partner;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Validator;

/**
 * POST /partner/store/pause: `minutes` is required; null pauses until the stall reopens. `""` is an error, not null:
 * the global empty-string-to-null conversion is off for this route (bootstrap/app.php) and `after()` refuses it (rules skip an empty string).
 */
class StorePauseRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return ['minutes' => ['present', 'nullable', 'integer:strict', 'in:15,30,60']];
    }

    /** @return list<callable> */
    public function after(): array
    {
        return [fn (Validator $v) => $this->input('minutes') !== '' || $v->errors()->add('minutes', 'The minutes must be 15, 30, 60 or null.')];
    }
}
