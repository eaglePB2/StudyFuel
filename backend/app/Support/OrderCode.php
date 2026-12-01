<?php

namespace App\Support;

use App\Models\Order;
use Closure;
use RuntimeException;

/** Order codes read out at the stall: `SF-` + 6 characters without 0/O/1/I (docs/api/checkout-v1.md). */
final class OrderCode
{
    private const ALPHABET = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

    public static function make(): string
    {
        $code = '';
        for ($i = 0; $i < 6; $i++) {
            $code .= self::ALPHABET[random_int(0, strlen(self::ALPHABET) - 1)];
        }

        return 'SF-'.$code;
    }

    /** A code no order uses yet; retries on collision. `$make` exists so a test can force collisions. */
    public static function unique(?Closure $make = null): string
    {
        $make ??= self::make(...);

        for ($attempt = 0; $attempt < 10; $attempt++) {
            $code = $make();
            if (! Order::query()->where('code', $code)->exists()) {
                return $code;
            }
        }

        throw new RuntimeException('Could not generate a unique order code.');
    }
}
