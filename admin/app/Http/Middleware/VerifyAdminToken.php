<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use App\Helpers\JwtHelper;
use App\Models\Admin;
use Symfony\Component\HttpFoundation\Response;

class VerifyAdminToken
{
    /**
     * Handle an incoming request.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $token = null;

        // 1. Try to read token from Authorization header
        $authHeader = $request->header('Authorization');
        if ($authHeader && preg_match('/Bearer\s(\S+)/', $authHeader, $matches)) {
            $token = $matches[1];
        }

        // 2. Fallback to cookie
        if (!$token) {
            $token = $request->cookie('admin_token');
        }

        if ($token) {
            $payload = JwtHelper::decode($token);
            if ($payload && isset($payload['admin_id'])) {
                $admin = Admin::find($payload['admin_id']);
                if ($admin) {
                    // Set admin in request attributes for controllers
                    $request->attributes->set('authenticated_admin', $admin);
                    
                    // Share admin info with all Blade views dynamically
                    view()->share('authenticated_admin', $admin);

                    return $next($request);
                }
            }
        }

        // Token is missing, invalid, or expired
        if (!$request->acceptsHtml() || 
            $request->expectsJson() || 
            $request->is('api/*') || 
            $request->ajax() || 
            str_contains($request->getPathInfo(), '/api/') || 
            !$request->isMethod('GET')
        ) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        return redirect()->to('/admin/login');
    }
}
