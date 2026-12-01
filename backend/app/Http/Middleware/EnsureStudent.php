<?php

namespace App\Http\Middleware;

use App\Enums\ApiError;
use App\Enums\Role;
use App\Exceptions\ApiException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Student-only endpoints: any other role gets 403 forbidden. The check is on the server, not in the app. */
class EnsureStudent
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()?->role !== Role::Student) {
            throw new ApiException(ApiError::Forbidden);
        }

        return $next($request);
    }
}
