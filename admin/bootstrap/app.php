<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Illuminate\Auth\AuthenticationException;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Symfony\Component\HttpKernel\Exception\BadRequestHttpException;
use Illuminate\Support\Facades\Log;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->trustProxies(at: '*');
        $middleware->append(\App\Http\Middleware\GzipCompression::class);
        $middleware->alias([
            'admin.auth'     => \App\Http\Middleware\AdminAuthenticated::class,
            'admin.guest'    => \App\Http\Middleware\AdminGuest::class,
            'admin.token'    => \App\Http\Middleware\VerifyAdminToken::class,
            'jwt.auth'       => \App\Http\Middleware\JwtAuthMiddleware::class,
            'restaurant.jwt' => \App\Http\Middleware\RestaurantJwtAuthMiddleware::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        $exceptions->render(function (Throwable $e, Request $request) {
            if (!$request->is('api/*') && !$request->expectsJson()) {
                return null;
            }

            if ($e instanceof ValidationException) {
                return response()->json([
                    'status'  => false,
                    'success' => false,
                    'message' => 'Validation Error',
                    'data'    => null,
                    'errors'  => $e->errors(),
                ], 422);
            }

            if ($e instanceof AuthenticationException) {
                Log::warning('Authentication failure', ['url' => $request->fullUrl(), 'ip' => $request->ip()]);
                return response()->json([
                    'status'  => false,
                    'success' => false,
                    'message' => 'Unauthenticated',
                    'data'    => null,
                    'errors'  => ['auth' => 'Authentication required'],
                ], 401);
            }

            if ($e instanceof AccessDeniedHttpException) {
                Log::warning('Forbidden access attempt', ['url' => $request->fullUrl(), 'ip' => $request->ip()]);
                return response()->json([
                    'status'  => false,
                    'success' => false,
                    'message' => 'Forbidden',
                    'data'    => null,
                    'errors'  => ['permission' => 'Access denied'],
                ], 403);
            }

            if ($e instanceof NotFoundHttpException || $e instanceof ModelNotFoundException) {
                return response()->json([
                    'status'  => false,
                    'success' => false,
                    'message' => 'Resource Not Found',
                    'data'    => null,
                    'errors'  => ['resource' => 'The requested resource could not be found'],
                ], 404);
            }

            if ($e instanceof ConflictHttpException) {
                return response()->json([
                    'status'  => false,
                    'success' => false,
                    'message' => $e->getMessage() ?: 'Resource Conflict',
                    'data'    => null,
                    'errors'  => ['conflict' => $e->getMessage()],
                ], 409);
            }

            if ($e instanceof BadRequestHttpException || $e instanceof \InvalidArgumentException) {
                return response()->json([
                    'status'  => false,
                    'success' => false,
                    'message' => $e->getMessage() ?: 'Bad Request',
                    'data'    => null,
                    'errors'  => null,
                ], 400);
            }

            // Log critical server error for API calls
            Log::error('Critical API Failure: ' . $e->getMessage(), [
                'url'       => $request->fullUrl(),
                'method'    => $request->method(),
                'ip'        => $request->ip(),
                'file'      => $e->getFile(),
                'line'      => $e->getLine(),
                'trace'     => $e->getTraceAsString(),
            ]);

            return response()->json([
                'status'  => false,
                'success' => false,
                'message' => 'Internal Server Error',
                'data'    => null,
                'errors'  => config('app.debug') ? $e->getMessage() : 'An unexpected server error occurred.',
            ], 500);
        });
    })->create();
