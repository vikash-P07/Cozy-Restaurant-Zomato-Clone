<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

/**
 * Middleware: AdminAuthenticated
 *
 * Protects all admin web routes.
 * - If authenticated via the 'admin' guard → allow through.
 * - If it's an API/AJAX request → return 401 JSON.
 * - Otherwise → redirect to login page.
 */
class AdminAuthenticated
{
    public function handle(Request $request, Closure $next): Response
    {
        if (Auth::guard('admin')->check()) {
            // Share the authenticated admin with all Blade views
            view()->share('authenticated_admin', Auth::guard('admin')->user());
            return $next($request);
        }

        // API / AJAX requests get a JSON 401
        if ($request->expectsJson() || $request->is('api/*')) {
            return response()->json(['message' => 'Unauthenticated.'], 401);
        }

        // Web requests: store intended URL and redirect to login
        return redirect()->guest(route('admin.login'));
    }
}
