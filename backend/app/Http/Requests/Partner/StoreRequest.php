<?php

namespace App\Http\Requests\Partner;

use App\Models\Merchant;
use Closure;
use App\Rules\NoControlCharacters;
use Illuminate\Foundation\Http\FormRequest;

/** PATCH /partner/store: any subset of the profile fields (the trim and empty-to-null middleware run first). */
class StoreRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'bail', 'string', 'min:2', 'max:80', new NoControlCharacters, $this->uniqueAmongOthers(...)],
            'description' => ['sometimes', 'bail', 'nullable', 'string', 'max:500', new NoControlCharacters(allowNewlines: true)],
            'address' => ['sometimes', 'bail', 'nullable', 'string', 'max:200', new NoControlCharacters],
            // Landlines too, so not the student mobile rule: digits, spaces, '-', optional leading '+'.
            'phone' => ['sometimes', 'bail', 'nullable', 'string', 'regex:/^\+?[0-9 -]+$/', 'min:7', 'max:20'],
            'email' => ['sometimes', 'bail', 'nullable', 'string', 'email', 'max:120'],
            'slot_capacity' => ['sometimes', 'bail', 'required', 'integer', 'between:1,50'],
        ];
    }

    /** Case-insensitive among the other shops; the shop's own name is fine. */
    private function uniqueAmongOthers(string $attribute, mixed $value, Closure $fail): void
    {
        $taken = Merchant::query()
            ->whereRaw('lower(name) = ?', [mb_strtolower($value)])
            ->whereKeyNot($this->user()->merchant->id)
            ->exists();

        $taken && $fail('Another stall already uses this name.');
    }
}
