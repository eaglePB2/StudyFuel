<?php

namespace App\Enums;

use Illuminate\Http\JsonResponse;

/**
 * Every machine-readable error `code` of the API (docs/api/auth-v1.md), with its status and fallback message.
 */
enum ApiError: string
{
    case Unauthenticated = 'unauthenticated';
    case AccountDeactivated = 'account_deactivated';
    case EmailUnverified = 'email_unverified';
    case InvalidCredentials = 'invalid_credentials';
    case InvalidCode = 'invalid_code';
    case CodeExpired = 'code_expired';
    case TooManyAttempts = 'too_many_attempts';
    case Throttled = 'throttled';
    case NotFound = 'not_found';

    public function status(): int
    {
        return match ($this) {
            self::Unauthenticated => 401,
            self::AccountDeactivated, self::EmailUnverified => 403,
            self::NotFound => 404,
            self::Throttled => 429,
            default => 422,
        };
    }

    public function message(): string
    {
        return match ($this) {
            self::Unauthenticated => 'Unauthenticated.',
            self::AccountDeactivated => 'This account has been deactivated.',
            self::EmailUnverified => 'Your email address is not verified.',
            self::InvalidCredentials => 'The email or password is incorrect.',
            self::InvalidCode => 'The code is incorrect.',
            self::CodeExpired => 'The code has expired. Request a new one.',
            self::TooManyAttempts => 'Too many wrong attempts. Request a new code.',
            self::Throttled => 'Too many requests. Try again later.',
            self::NotFound => 'Not found.',
        };
    }

    /**
     * @param  array<string, mixed>  $extra
     * @param  array<string, string>  $headers
     */
    public function response(array $extra = [], array $headers = []): JsonResponse
    {
        return response()->json(
            ['message' => $this->message(), 'code' => $this->value] + $extra,
            $this->status(),
            $headers,
        );
    }
}
