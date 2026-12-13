<?php

namespace App\Http\Requests\Profile;

use App\Support\MalaysianPhone;
use App\Rules\NoControlCharacters;
use Illuminate\Foundation\Http\FormRequest;

class UpdateProfileRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        if (is_string($this->phone)) {
            $this->merge(['phone' => MalaysianPhone::normalise($this->phone)]);
        }
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'string', 'max:100', new NoControlCharacters],
            'phone' => ['sometimes', 'nullable', 'string', 'regex:'.MalaysianPhone::PATTERN],
        ];
    }

    /** @return array<string, string> */
    public function messages(): array
    {
        return ['phone.regex' => MalaysianPhone::MESSAGE];
    }
}
