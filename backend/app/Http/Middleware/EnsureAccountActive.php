<?php

namespace App\Http\Middleware;

use App\Enums\ApiError;
use App\Exceptions\ApiException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Authenticated calls from a deactivated account get 403 account_deactivated, even with a still-valid token. */
class EnsureAccountActive
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()?->deactivated_at) {
            throw new ApiException(ApiError::AccountDeactivated);
        }

        return $next($request);
    }
}
