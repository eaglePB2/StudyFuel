<?php

namespace App\Support;

final class MalaysianPhone
{
    /** Shape of a normalised number, for validation. */
    public const PATTERN = '/^\+601\d{8,9}$/';

    public const MESSAGE = 'The phone must be a Malaysian mobile number.';

    /**
     * Normalise a Malaysian mobile number (01XXXXXXXX(X), 601…, +601…, spaces/dashes allowed)
     * to E.164 `+601…`. Anything else is returned unchanged for validation to reject.
     */
    public static function normalise(string $input): string
    {
        $digits = preg_replace('/[\s-]+/', '', $input);

        return preg_match('/^(?:\+?60|0)(1\d{8,9})$/', $digits, $m) ? '+60'.$m[1] : $input;
    }
}
