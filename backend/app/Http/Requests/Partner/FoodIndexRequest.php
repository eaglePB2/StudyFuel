<?php

namespace App\Http\Requests\Partner;

use Closure;
use Illuminate\Foundation\Http\FormRequest;

class FoodIndexRequest extends FormRequest
{
    /** The search box: short, valid UTF-8, no control characters. Also used by the tag suggestions. */
    public static function qRules(): array
    {
        return ['nullable', 'bail', 'string', 'max:100', function (string $attribute, mixed $value, Closure $fail) {
            if (! mb_check_encoding($value, 'UTF-8') || preg_match('/[\x00-\x1F\x7F]/', $value)) {
                $fail('The search text is not valid.');
            }
        }];
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'filter' => ['nullable', 'in:all,on,off,low_stock'],
            'q' => self::qRules(),
        ];
    }
}
