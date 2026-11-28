<?php

namespace App\Support;

use Illuminate\Support\Facades\Hash;

/**
 * Burns one hash check for lookups that found no account, so "unknown" costs the same as "known".
 * The dummy is hashed once per process with the configured hasher, so the check has the same cost as a real one.
 */
final class DummyHash
{
    private static ?string $hash = null;

    public static function check(string $value): void
    {
        Hash::check($value, self::$hash ??= Hash::make(bin2hex(random_bytes(16))));
    }
}
