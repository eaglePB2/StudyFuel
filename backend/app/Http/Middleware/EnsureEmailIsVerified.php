<?php

namespace App\Http\Middleware;

use App\Enums\ApiError;
use App\Exceptions\ApiException;
use Closure;
use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Replaces the stock `verified` middleware: JSON 403 email_unverified instead of a redirect/abort. */
class EnsureEmailIsVerified
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user instanceof MustVerifyEmail && ! $user->hasVerifiedEmail()) {
            throw new ApiException(ApiError::EmailUnverified);
        }

        return $next($request);
    }
}
