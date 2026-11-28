<?php

namespace App\Support;

final class Email
{
    /**
     * The one email normalisation: trim + lowercase. Non-strings (arrays, null) give null.
     * Shared by request validation and the login throttle key, so they can never disagree.
     */
    public static function normalise(mixed $value): ?string
    {
        return is_string($value) ? strtolower(trim($value)) : null;
    }
}
