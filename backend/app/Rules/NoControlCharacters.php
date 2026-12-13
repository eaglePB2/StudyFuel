<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

/**
 * Refuses control characters (NUL, which PostgreSQL would cut the text at, and the rest of C0 plus DEL).
 * Tab, line feed and carriage return are allowed only for multi-line text (`$allowNewlines`).
 */
class NoControlCharacters implements ValidationRule
{
    public function __construct(private readonly bool $allowNewlines = false) {}

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        $pattern = $this->allowNewlines ? '/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/' : '/[\x00-\x1F\x7F]/';

        if (is_string($value) && preg_match($pattern, $value)) {
            $fail('The :attribute must not contain control characters.');
        }
    }
}
