<?php

namespace App\Http\Requests\Auth;

use App\Support\Email;
use App\Support\MalaysianPhone;
use Closure;
use App\Rules\NoControlCharacters;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rules\Password;

class RegisterRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        $this->merge(array_filter([
            'email' => Email::normalise($this->input('email')),
            'phone' => is_string($this->phone) ? MalaysianPhone::normalise($this->phone) : null,
        ], fn ($v) => $v !== null));
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:100', new NoControlCharacters],
            'email' => ['bail', 'required', 'string', 'email', 'max:255', 'unique:users,email', $this->universityEmail(...)],
            'phone' => ['required', 'string', 'regex:'.MalaysianPhone::PATTERN],
            'password' => ['required', 'string', 'confirmed', Password::min(8)->letters()->numbers()],
            'device_name' => ['required', 'string', 'max:100', new NoControlCharacters],
        ];
    }

    /** @return array<string, string> */
    public function messages(): array
    {
        return ['phone.regex' => MalaysianPhone::MESSAGE];
    }

    private function universityEmail(string $attribute, mixed $value, Closure $fail): void
    {
        $domain = substr(strrchr((string) $value, '@') ?: '', 1);

        if (! in_array(strtolower($domain), config('studyfuel.allowed_student_email_domains'), true)) {
            $fail('The email must be a university email.');
        }
    }
}
