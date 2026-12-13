<?php

namespace App\Http\Requests\Auth;

use App\Rules\NoControlCharacters;
use Illuminate\Foundation\Http\FormRequest;

class LoginRequest extends FormRequest
{
    use NormalisesEmail;

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'email' => ['required', 'string'],
            'password' => ['required', 'string'],
            'device_name' => ['required', 'string', 'max:100', new NoControlCharacters],
        ];
    }
}
