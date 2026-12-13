<?php

namespace App\Http\Requests\Partner;

use App\Models\Tag;
use Closure;
use App\Rules\NoControlCharacters;
use Illuminate\Foundation\Http\FormRequest;

/** Create (POST) and quick edit (PATCH: the same rules, each field optional). */
class FoodRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        $when = $this->isMethod('PATCH') ? 'sometimes' : 'required';

        return [
            'name' => [$when, 'bail', 'string', 'min:2', 'max:80', new NoControlCharacters, $this->uniqueInShop(...)],
            'description' => ['sometimes', 'bail', 'nullable', 'string', 'max:500', new NoControlCharacters(allowNewlines: true)],
            'price_sen' => [$when, 'integer:strict', 'between:10,100000'],
            'stock' => [$when, 'integer:strict', 'between:0,9999'],
            'is_active' => ['sometimes', 'boolean:strict'],
            'tags' => ['sometimes', 'array', 'max:5'],
            'tags.*' => ['bail', 'required', 'string', $this->validTag(...)],
        ];
    }

    /**
     * Distinct normalised tag names, in request order.
     *
     * @return list<string>
     */
    public function tagNames(): array
    {
        return array_values(array_unique(array_map(Tag::normalise(...), $this->validated('tags', []))));
    }

    /** Case-insensitive among the shop's non-deleted foods; a PATCH ignores the food itself. */
    private function uniqueInShop(string $attribute, mixed $value, Closure $fail): void
    {
        $taken = $this->user()->merchant->foods()
            ->whereRaw('lower(name) = ?', [mb_strtolower($value)])
            ->when($this->route('id'), fn ($q, $id) => $q->whereKeyNot($id))
            ->exists();

        $taken && $fail('You already have a food with this name.');
    }

    private function validTag(string $attribute, mixed $value, Closure $fail): void
    {
        if (! Tag::isValidName(Tag::normalise($value))) {
            $fail('A tag must be 2-24 letters or digits, with single spaces between words.');
        }
    }
}
