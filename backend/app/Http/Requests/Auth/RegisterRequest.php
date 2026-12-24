<?php

namespace App\Http\Requests\Auth;

use App\Rules\NoControlCharacters;
use App\Support\Email;
use App\Support\MalaysianPhone;
use Closure;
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
        $domain = rtrim(strtolower(substr(strrchr((string) $value, '@') ?: '', 1)), '.');

        // The domain itself or any subdomain of it (graduate.utm.my for utm.my). The leading dot keeps evilutm.my out.
        $allowed = collect(config('studyfuel.allowed_student_email_domains'))
            ->contains(fn (string $a) => $a !== '' && ($domain === $a || str_ends_with($domain, '.'.$a)));

        if (! $allowed) {
            $fail('The email must be a university email.');
        }
    }
}
