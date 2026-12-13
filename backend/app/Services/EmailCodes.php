<?php

namespace App\Services;

use App\Enums\ApiError;
use App\Enums\EmailCodePurpose;
use App\Models\User;
use App\Notifications\EmailCodeNotification;
use App\Support\DummyHash;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;

/**
 * The one place that issues and checks 6-digit email codes (verify and reset share it).
 * Stored hashed; one row per user+purpose; 15 minutes; deleted on use. Wrong guesses are counted per code AND per client IP
 * (5 each): an attacker's guesses burn the code only for the attacker's IP, never for the owner on another IP.
 */
class EmailCodes
{
    public const MINUTES = 15;

    public const MAX_ATTEMPTS = 5;

    /** Create (replacing any earlier) code for the user and purpose, and email it. */
    public function send(User $user, EmailCodePurpose $purpose): void
    {
        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        DB::table('email_codes')->upsert([[
            'user_id' => $user->id,
            'purpose' => $purpose->value,
            'code_hash' => Hash::make($code),
            'attempts' => 0, // shortcut: unused since attempts are counted per IP in the cache; drop the column in a later migration
            'expires_at' => now()->addMinutes(self::MINUTES),
            'created_at' => now(),
        ]], ['user_id', 'purpose'], ['code_hash', 'attempts', 'expires_at', 'created_at']);

        $user->notify(new EmailCodeNotification($purpose, $code, self::MINUTES));
    }

    /**
     * Check the code and delete it on success. Returns null on success, else invalid_code | code_expired |
     * too_many_attempts. It returns instead of throwing so a caller can run it inside its own transaction
     * without a throw rolling back the attempt counter.
     */
    public function consume(User $user, EmailCodePurpose $purpose, string $code): ?ApiError
    {
        return DB::transaction(function () use ($user, $purpose, $code): ?ApiError {
            $row = DB::table('email_codes')
                ->where('user_id', $user->id)->where('purpose', $purpose->value)
                ->lockForUpdate()->first();

            // Every failure costs exactly one hash check (the early exits burn a dummy one), so response
            // time says nothing about whether a code exists, is burned or has expired.
            if (! $row) {
                DummyHash::check($code);

                return ApiError::InvalidCode;
            }
            $key = 'email-code:'.sha1("{$user->id}|{$purpose->value}|{$row->code_hash}|".request()->ip()); // a new code has a new hash: fresh budget
            if (RateLimiter::tooManyAttempts($key, self::MAX_ATTEMPTS)) {
                DummyHash::check($code);

                return ApiError::TooManyAttempts;
            }
            if (now()->greaterThan($row->expires_at)) {
                DummyHash::check($code);

                return ApiError::CodeExpired;
            }
            if (! Hash::check($code, $row->code_hash)) {
                RateLimiter::hit($key, self::MINUTES * 60);

                return RateLimiter::tooManyAttempts($key, self::MAX_ATTEMPTS) ? ApiError::TooManyAttempts : ApiError::InvalidCode;
            }

            DB::table('email_codes')->where('user_id', $user->id)->where('purpose', $purpose->value)->delete();

            return null;
        });
    }
}
