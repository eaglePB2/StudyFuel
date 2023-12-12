<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class SuperadminMiddleware
{
    /**
     * Handle an incoming request.
     *
     * @param  \Closure(\Illuminate\Http\Request): (\Symfony\Component\HttpFoundation\Response)  $next
     */
    public function handle(Request $request, Closure $next): Response
    {
        // Check if the authenticated user is a superadmin
        if ($request->user() && $request->user()->isSuperadmin()) {
            return $next($request);
        }

        // If not a superadmin, you can customize the response or redirect to a different page
        abort(403, 'Unauthorized. Only superadmins can perform this action.');
    }
}
