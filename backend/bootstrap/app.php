<?php

use App\Enums\ApiError;
use App\Http\Middleware\EnsureAccountActive;
use App\Http\Middleware\EnsureEmailIsVerified;
use App\Http\Middleware\EnsureMerchant;
use App\Http\Middleware\EnsureStudent;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // An empty `minutes` must stay "" so StorePauseRequest can refuse it (null means "pause until reopened").
        $middleware->convertEmptyStringsToNull(except: [fn (Request $request) => $request->is('api/v1/partner/store/pause')]);
        $middleware->alias([
            'active' => EnsureAccountActive::class,
            'verified' => EnsureEmailIsVerified::class, // JSON 403 email_unverified, not the stock redirect
            'student' => EnsureStudent::class,
            'merchant' => EnsureMerchant::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );
        // Only the API answers in JSON: the admin panel's guests must still be redirected to /admin/login.
        $isApi = fn (Request $request) => $request->is('api/*') || $request->expectsJson();
        $exceptions->render(fn (AuthenticationException $e, Request $request) => $isApi($request) ? ApiError::Unauthenticated->response() : null);
        // Any unknown /api route or missing model gets the same JSON shape as an unknown browse id.
        $notFound = fn (Throwable $e, Request $request) => $isApi($request)
            ? ApiError::NotFound->response()
            : null;
        $exceptions->render(fn (NotFoundHttpException $e, Request $request) => $notFound($e, $request));
        $exceptions->render(fn (ModelNotFoundException $e, Request $request) => $notFound($e, $request));
        $exceptions->render(fn (ThrottleRequestsException $e) => ApiError::Throttled->response(
            ['retry_after' => (int) ($e->getHeaders()['Retry-After'] ?? 60)],
            $e->getHeaders(),
        ));
    })->create();
