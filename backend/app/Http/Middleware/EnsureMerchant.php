<?php

namespace App\Http\Middleware;

use App\Enums\ApiError;
use App\Enums\Role;
use App\Exceptions\ApiException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Partner endpoints: a merchant account that owns a shop; anyone else gets 403 forbidden. */
class EnsureMerchant
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();
        if ($user?->role !== Role::Merchant || $user->merchant === null) {
            throw new ApiException(ApiError::Forbidden);
        }

        return $next($request);
    }
}
