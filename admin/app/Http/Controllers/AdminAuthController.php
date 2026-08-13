<?php

namespace App\Http\Controllers;

use App\Models\Admin;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

class AdminAuthController extends Controller
{
    /**
     * Show the admin login page.
     * GET /admin/login
     * If already authenticated, redirect to dashboard.
     */
    public function showLogin()
    {
        if (Auth::guard('admin')->check()) {
            return redirect()->route('admin.dashboard');
        }

        return view('admin.login');
    }

    /**
     * Handle the admin login form submission.
     * POST /admin/login
     */
    public function login(Request $request)
    {
        // 1. Validate inputs
        $request->validate([
            'email'    => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'min:1'],
        ]);

        $email    = strtolower(trim($request->email));
        $password = $request->password;
        $remember = $request->boolean('remember');

        // 2. Rate limiting — 5 attempts per 15 minutes
        $rateLimitKey = 'admin_login:' . $request->ip() . ':' . $email;

        if (RateLimiter::tooManyAttempts($rateLimitKey, 5)) {
            $seconds = RateLimiter::availableIn($rateLimitKey);
            $minutes = ceil($seconds / 60);

            return $this->loginError(
                "Too many login attempts. Please try again in {$minutes} minute(s).",
                429
            );
        }

        // 3. Find the admin
        $admin = Admin::where('email', $email)->first();

        if (!$admin) {
            RateLimiter::hit($rateLimitKey, 900);
            Log::warning('Admin login: email not found', ['email' => $email, 'ip' => $request->ip()]);
            return $this->loginError('These credentials do not match our records.');
        }

        // 4. Check account lock
        if ($admin->isLocked()) {
            $unlockAt = $admin->locked_until->diffForHumans();
            return $this->loginError("Account temporarily locked. Try again {$unlockAt}.");
        }

        // 5. Verify password
        if (!Hash::check($password, $admin->password)) {
            RateLimiter::hit($rateLimitKey, 900);

            // Track failed attempts and lock after 5
            $admin->increment('login_attempts');
            if ($admin->login_attempts >= 5) {
                $admin->locked_until = Carbon::now()->addMinutes(15);
                $admin->save();
                return $this->loginError('Too many failed attempts. Account locked for 15 minutes.');
            }
            $admin->save();

            Log::warning('Admin login: wrong password', ['email' => $email, 'ip' => $request->ip()]);
            return $this->loginError('These credentials do not match our records.');
        }

        // 6. Check account status
        if (!$admin->isActive()) {
            $statusMsg = match ($admin->status) {
                'inactive'  => 'Your account is inactive. Contact a super admin.',
                'suspended' => 'Your account has been suspended. Contact support.',
                default     => 'Your account is not active.',
            };
            return $this->loginError($statusMsg);
        }

        // 7. Authentication succeeded — clear rate limit & failed attempts
        RateLimiter::clear($rateLimitKey);
        $admin->login_attempts = 0;
        $admin->locked_until   = null;
        $admin->last_login_at  = Carbon::now();
        $admin->save();

        // Log to admin_login_histories
        \App\Models\AdminLoginHistory::create([
            'admin_id' => $admin->id,
            'ip_address' => $request->ip(),
            'user_agent' => $request->header('User-Agent'),
            'status' => 'success'
        ]);

        // 8. Login with Laravel's session guard
        Auth::guard('admin')->login($admin, $remember);

        // 9. Regenerate session to prevent fixation attacks
        $request->session()->regenerate();

        Log::info('Admin login: success', ['admin_id' => $admin->id, 'email' => $admin->email, 'ip' => $request->ip()]);

        // 10. Redirect to dashboard
        return redirect()->intended(route('admin.dashboard'));
    }

    /**
     * Logout the admin.
     * POST /admin/logout
     */
    public function logout(Request $request)
    {
        Log::info('Admin logout', ['admin_id' => Auth::guard('admin')->id()]);

        Auth::guard('admin')->logout();

        // Invalidate session and regenerate CSRF token
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login')->with('status', 'You have been logged out successfully.');
    }

    /**
     * Helper: return login error (JSON for AJAX, redirect for web form).
     */
    private function loginError(string $message, int $status = 422)
    {
        if (request()->expectsJson()) {
            return response()->json(['message' => $message], $status);
        }

        return back()
            ->withInput(request()->only('email', 'remember'))
            ->withErrors(['email' => $message]);
    }
}
