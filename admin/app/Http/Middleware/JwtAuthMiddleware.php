<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use App\Models\User;
use Illuminate\Support\Facades\Auth;

class JwtAuthMiddleware
{
    /**
     * Handle an incoming request.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $authHeader = $request->header('Authorization');

        if (!$authHeader || !str_starts_with($authHeader, 'Bearer ')) {
            return response()->json([
                'status' => false,
                'message' => 'Unauthorized: Token missing',
                'data' => null,
                'errors' => ['token' => 'Bearer token is missing']
            ], 401);
        }

        $token = substr($authHeader, 7);
        $parts = explode('.', $token);

        if (count($parts) !== 3) {
            return response()->json([
                'status' => false,
                'message' => 'Unauthorized: Invalid token format',
                'data' => null,
                'errors' => ['token' => 'Token format is invalid']
            ], 401);
        }

        list($headerEncoded, $payloadEncoded, $signatureEncoded) = $parts;

        // Verify signature
        $signature = hash_hmac('sha256', $headerEncoded . "." . $payloadEncoded, config('app.key'), true);
        $expectedSignatureEncoded = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($signature));

        if (!hash_equals($expectedSignatureEncoded, $signatureEncoded)) {
            return response()->json([
                'status' => false,
                'message' => 'Unauthorized: Invalid token signature',
                'data' => null,
                'errors' => ['token' => 'Token signature is invalid']
            ], 401);
        }

        $payloadDecoded = base64_decode(str_replace(['-','_'], ['+','/'], $payloadEncoded));
        $data = json_decode($payloadDecoded, true);

        if (!$data || !isset($data['exp']) || time() >= $data['exp']) {
            return response()->json([
                'status' => false,
                'message' => 'Unauthorized: Token expired',
                'data' => null,
                'errors' => ['token' => 'Token has expired']
            ], 401);
        }

        $userId = isset($data['id']) ? (int)$data['id'] : (isset($data['sub']) ? (int)$data['sub'] : (isset($data['user_id']) ? (int)$data['user_id'] : null));
        $user = $userId ? User::find($userId) : null;

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'Unauthorized: User not found',
                'data' => null,
                'errors' => ['user' => 'User does not exist']
            ], 401);
        }

        if ($user->status !== 'active') {
            return response()->json([
                'status' => false,
                'message' => 'Unauthorized: User account status is ' . $user->status,
                'data' => null,
                'errors' => ['user' => 'User account is not active']
            ], 403);
        }

        // Login user to framework session/auth
        Auth::login($user);

        return $next($request);
    }
}
