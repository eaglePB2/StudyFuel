<?php

namespace App\Http\Requests\Browse;

use App\Rules\NoControlCharacters;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class FoodIndexRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        // PostgreSQL rejects invalid UTF-8 (500), so refuse it here (422).
        $utf8 = function (string $attribute, mixed $value, \Closure $fail): void {
            if (is_string($value) && ! mb_check_encoding($value, 'UTF-8')) {
                $fail('The :attribute must be valid UTF-8 text.');
            }
        };

        return [
            'q' => ['nullable', 'string', $utf8, 'max:100', new NoControlCharacters(allowNewlines: true)], // tab/CR/LF are pasted whitespace, searched as spaces
            'tags' => ['nullable', 'array', 'max:20'],
            'tags.*' => ['string', $utf8, 'max:50'],
            'merchant_id' => ['nullable', 'integer', 'min:1', 'max:9223372036854775807'],
            'sort' => ['nullable', Rule::in(['popular', 'name', 'price'])],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ];
    }
}
