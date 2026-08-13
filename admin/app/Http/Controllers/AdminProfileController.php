<?php

namespace App\Http\Controllers;

use App\Models\Admin;
use App\Models\AdminLoginHistory;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;
use Illuminate\Support\Carbon;

class AdminProfileController extends Controller
{
    /**
     * Get the authenticated admin profile details.
     */
    public function getProfile()
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        return response()->json([
            'status' => 'success',
            'data' => $admin
        ], 200);
    }

    /**
     * Update the profile personal and contact details.
     */
    public function updateProfile(Request $request)
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:admins,email,' . $admin->id,
            'username' => 'nullable|string|max:50|unique:admins,username,' . $admin->id,
            'phone' => 'nullable|string|max:20|unique:admins,phone,' . $admin->id,
            'gender' => 'nullable|string|in:Male,Female,Other,Prefer not to say',
            'dob' => 'nullable|date',
            'address' => 'nullable|string',
            'city' => 'nullable|string|max:100',
            'state' => 'nullable|string|max:100',
            'country' => 'nullable|string|max:100',
            'pincode' => 'nullable|string|max:20',
        ]);

        $admin->update($request->only([
            'name', 'email', 'username', 'phone', 'gender', 'dob', 
            'address', 'city', 'state', 'country', 'pincode'
        ]));

        return response()->json([
            'status' => 'success',
            'message' => 'Profile updated successfully',
            'data' => $admin
        ], 200);
    }

    /**
     * Upload and update profile photo.
     */
    public function uploadPhoto(Request $request)
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $request->validate([
            'photo' => 'required|image|max:2048' // Max 2MB
        ]);

        if ($request->hasFile('photo')) {
            // Delete old avatar if exists in uploads directory
            if ($admin->avatar) {
                $oldPath = public_path(parse_url($admin->avatar, PHP_URL_PATH));
                if (file_exists($oldPath) && is_file($oldPath)) {
                    @unlink($oldPath);
                }
            }

            $file = $request->file('photo');
            $filename = 'admin_' . $admin->id . '_' . time() . '.' . $file->getClientOriginalExtension();
            $file->move(public_path('uploads'), $filename);
            
            $url = asset('uploads/' . $filename);
            $admin->avatar = $url;
            $admin->save();

            return response()->json([
                'status' => 'success',
                'message' => 'Profile photo updated successfully',
                'url' => $url
            ], 200);
        }

        return response()->json([
            'status' => 'error',
            'message' => 'No photo file uploaded'
        ], 400);
    }

    /**
     * Change admin account password.
     */
    public function changePassword(Request $request)
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $request->validate([
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:6',
            'confirm_password' => 'required|string|same:new_password'
        ]);

        if (!Hash::check($request->current_password, $admin->password)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Current password is incorrect'
            ], 422);
        }

        $admin->password = Hash::make($request->new_password);
        $admin->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Password changed successfully'
        ], 200);
    }

    /**
     * Toggle Two-Factor Authentication status.
     */
    public function toggleTwoFactor(Request $request)
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $request->validate([
            'enabled' => 'required|boolean'
        ]);

        $admin->two_factor_enabled = $request->enabled;
        $admin->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Two-Factor Authentication status updated successfully',
            'two_factor_enabled' => $admin->two_factor_enabled
        ], 200);
    }

    /**
     * Get login history.
     */
    public function getLoginHistory()
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $histories = AdminLoginHistory::where('admin_id', $admin->id)
            ->orderBy('created_at', 'desc')
            ->take(15)
            ->get()
            ->map(function($log) {
                $parsed = $this->parseUserAgent($log->user_agent);
                return [
                    'id' => $log->id,
                    'ip_address' => $log->ip_address,
                    'status' => $log->status,
                    'browser' => $parsed['browser'],
                    'os' => $parsed['os'],
                    'device' => $parsed['device'],
                    'date' => Carbon::parse($log->created_at)->format('Y-m-d'),
                    'time' => Carbon::parse($log->created_at)->format('H:i:s'),
                ];
            });

        return response()->json([
            'status' => 'success',
            'data' => $histories
        ], 200);
    }

    /**
     * Get active sessions.
     */
    public function getActiveSessions()
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $sessions = DB::table('sessions')
            ->where('user_id', $admin->id)
            ->get()
            ->map(function($session) {
                $parsed = $this->parseUserAgent($session->user_agent);
                return [
                    'id' => $session->id,
                    'ip_address' => $session->ip_address,
                    'browser' => $parsed['browser'],
                    'os' => $parsed['os'],
                    'device' => $parsed['device'],
                    'last_activity' => Carbon::createFromTimestamp($session->last_activity)->diffForHumans(),
                    'is_current' => (session()->getId() === $session->id)
                ];
            });

        return response()->json([
            'status' => 'success',
            'data' => $sessions
        ], 200);
    }

    /**
     * Log out current session or delete a session.
     */
    public function logoutSession(Request $request)
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $request->validate([
            'session_id' => 'required|string'
        ]);

        DB::table('sessions')
            ->where('id', $request->session_id)
            ->where('user_id', $admin->id)
            ->delete();

        // If the deleted session was the current one, log out the user
        if (session()->getId() === $request->session_id) {
            Auth::guard('admin')->logout();
            session()->invalidate();
            session()->regenerateToken();
            return response()->json([
                'status' => 'success',
                'redirect' => true
            ], 200);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Session terminated successfully'
        ], 200);
    }

    /**
     * Delete/Suspend the admin account.
     */
    public function deleteAccount(Request $request)
    {
        $admin = Auth::guard('admin')->user();
        if (!$admin) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $request->validate([
            'password' => 'required|string'
        ]);

        if (!Hash::check($request->password, $admin->password)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Password verification failed'
            ], 422);
        }

        // Soft delete: set status to inactive and suspend
        $admin->status = 'inactive';
        if ($admin->avatar) {
            $oldPath = public_path(parse_url($admin->avatar, PHP_URL_PATH));
            if (file_exists($oldPath) && is_file($oldPath)) {
                @unlink($oldPath);
            }
            $admin->avatar = null;
        }
        $admin->save();

        Auth::guard('admin')->logout();
        session()->invalidate();
        session()->regenerateToken();

        return response()->json([
            'status' => 'success',
            'message' => 'Account deleted successfully'
        ], 200);
    }

    /**
     * Helper: Parse user agent string to extract basic browser, OS, and device info.
     */
    private function parseUserAgent($userAgent)
    {
        $browser = 'Unknown Browser';
        $os = 'Unknown OS';
        $device = 'Desktop';

        if (empty($userAgent)) {
            return compact('browser', 'os', 'device');
        }

        // Detect OS
        if (preg_match('/windows|win32/i', $userAgent)) {
            $os = 'Windows';
        } elseif (preg_match('/macintosh|mac os x/i', $userAgent)) {
            $os = 'macOS';
        } elseif (preg_match('/linux/i', $userAgent)) {
            $os = 'Linux';
        } elseif (preg_match('/android/i', $userAgent)) {
            $os = 'Android';
            $device = 'Mobile';
        } elseif (preg_match('/iphone|ipad|ipod/i', $userAgent)) {
            $os = 'iOS';
            $device = preg_match('/ipad/i', $userAgent) ? 'Tablet' : 'Mobile';
        }

        // Detect Browser
        if (preg_match('/chrome|crios/i', $userAgent) && !preg_match('/edge|edg/i', $userAgent)) {
            $browser = 'Chrome';
        } elseif (preg_match('/safari/i', $userAgent) && !preg_match('/chrome|crios/i', $userAgent)) {
            $browser = 'Safari';
        } elseif (preg_match('/firefox|fxios/i', $userAgent)) {
            $browser = 'Firefox';
        } elseif (preg_match('/edge|edg/i', $userAgent)) {
            $browser = 'Edge';
        } elseif (preg_match('/msie|trident/i', $userAgent)) {
            $browser = 'IE';
        }

        return compact('browser', 'os', 'device');
    }
}
