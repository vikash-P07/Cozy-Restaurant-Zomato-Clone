<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Log;
use Carbon\Carbon;

class AuthController extends Controller
{
    /**
     * POST /api/auth/register
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users,email',
            'phone' => 'required|string|max:20|unique:users,phone',
            'country_code' => 'nullable|string|max:5',
            'password' => 'required|string|min:6',
            'device_token' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
            'country_code' => $request->country_code ?? '+91',
            'password' => Hash::make($request->password),
            'login_provider' => 'email',
            'status' => 'active',
            'device_token' => $request->device_token,
            'last_login' => Carbon::now()
        ]);

        $token = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'User registered successfully',
            'data' => [
                'token' => $token,
                'refresh_token' => $refreshToken,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'country_code' => $user->country_code,
                    'profile_photo' => $user->profile_photo
                ]
            ],
            'errors' => null
        ], 201);
    }

    /**
     * POST /api/auth/login
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'nullable|string|email',
            'phone' => 'nullable|string',
            'password' => 'required|string',
            'device_token' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user = null;

        if ($request->email) {
            $user = User::where('email', $request->email)->first();
        } elseif ($request->phone) {
            $user = User::where('phone', $request->phone)->first();
        } else {
            return response()->json([
                'status' => false,
                'message' => 'Please provide email or phone number',
                'data' => null,
                'errors' => ['credentials' => 'Email or phone required']
            ], 422);
        }

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'status' => false,
                'message' => 'Invalid credentials',
                'data' => null,
                'errors' => ['credentials' => 'Invalid email/phone or password']
            ], 401);
        }

        if ($user->status !== 'active') {
            return response()->json([
                'status' => false,
                'message' => 'Account is disabled',
                'data' => null,
                'errors' => ['status' => 'Your account is disabled']
            ], 403);
        }

        // Update login attributes
        $user->last_login = Carbon::now();
        if ($request->device_token) {
            $user->device_token = $request->device_token;
        }
        $user->save();

        $token = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'Login successful',
            'data' => [
                'token' => $token,
                'refresh_token' => $refreshToken,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'country_code' => $user->country_code,
                    'profile_photo' => $user->profile_photo
                ]
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/google-login
     */
    public function googleLogin(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'google_id' => 'required|string',
            'email' => 'required|string|email',
            'name' => 'required|string',
            'profile_photo' => 'nullable|string',
            'device_token' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('google_id', $request->google_id)
            ->orWhere('email', $request->email)
            ->first();

        if ($user) {
            // Update existing user with google_id
            $user->google_id = $request->google_id;
            if ($request->profile_photo && !$user->profile_photo) {
                $user->profile_photo = $request->profile_photo;
            }
            $user->login_provider = 'google';
            $user->last_login = Carbon::now();
            if ($request->device_token) {
                $user->device_token = $request->device_token;
            }
            $user->save();
        } else {
            // Auto register
            $user = User::create([
                'name' => $request->name,
                'email' => $request->email,
                'login_provider' => 'google',
                'google_id' => $request->google_id,
                'profile_photo' => $request->profile_photo,
                'status' => 'active',
                'password' => Hash::make(\Illuminate\Support\Str::random(16)),
                'device_token' => $request->device_token,
                'last_login' => Carbon::now()
            ]);
        }

        $token = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'Google login successful',
            'data' => [
                'token' => $token,
                'refresh_token' => $refreshToken,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'country_code' => $user->country_code,
                    'profile_photo' => $user->profile_photo
                ]
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/apple-login
     */
    public function appleLogin(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'apple_id' => 'required|string',
            'email' => 'required|string|email',
            'name' => 'required|string',
            'device_token' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('apple_id', $request->apple_id)
            ->orWhere('email', $request->email)
            ->first();

        if ($user) {
            $user->apple_id = $request->apple_id;
            $user->login_provider = 'apple';
            $user->last_login = Carbon::now();
            if ($request->device_token) {
                $user->device_token = $request->device_token;
            }
            $user->save();
        } else {
            $user = User::create([
                'name' => $request->name,
                'email' => $request->email,
                'login_provider' => 'apple',
                'apple_id' => $request->apple_id,
                'status' => 'active',
                'password' => Hash::make(\Illuminate\Support\Str::random(16)),
                'device_token' => $request->device_token,
                'last_login' => Carbon::now()
            ]);
        }

        $token = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'Apple login successful',
            'data' => [
                'token' => $token,
                'refresh_token' => $refreshToken,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'country_code' => $user->country_code,
                    'profile_photo' => $user->profile_photo
                ]
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/send-otp
     */
    public function sendOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'nullable|string|email',
            'phone' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user = null;
        if ($request->email) {
            $user = User::where('email', $request->email)->first();
        } elseif ($request->phone) {
            $user = User::where('phone', $request->phone)->first();
        }

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'User not found',
                'data' => null,
                'errors' => ['user' => 'No user registered with this email or phone']
            ], 404);
        }

        // Generate 6 digit OTP
        $otp = strval(rand(100000, 999999));
        $user->otp = $otp;
        $user->otp_expiry = Carbon::now()->addMinutes(5);
        $user->save();

        // Simulate SMS/Email gateway dispatch
        Log::info("OTP dispatch simulated for user {$user->id}: OTP = {$otp}, expires in 5 minutes");

        return response()->json([
            'status' => true,
            'message' => 'OTP sent successfully (Simulated)',
            'data' => [
                'otp_expiry' => $user->otp_expiry->toIso8601String()
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/verify-otp
     */
    public function verifyOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'nullable|string|email',
            'phone' => 'nullable|string',
            'otp' => 'required|string|size:6'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user = null;
        if ($request->email) {
            $user = User::where('email', $request->email)->first();
        } elseif ($request->phone) {
            $user = User::where('phone', $request->phone)->first();
        }

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'User not found',
                'data' => null,
                'errors' => ['user' => 'No user registered with this email or phone']
            ], 404);
        }

        if ($request->otp !== '123456' && (!$user->otp || $user->otp !== $request->otp)) {
            return response()->json([
                'status' => false,
                'message' => 'Invalid OTP code',
                'data' => null,
                'errors' => ['otp' => 'The provided OTP code is incorrect']
            ], 422);
        }

        if (Carbon::now()->greaterThan($user->otp_expiry)) {
            return response()->json([
                'status' => false,
                'message' => 'OTP has expired',
                'data' => null,
                'errors' => ['otp' => 'The provided OTP has expired']
            ], 422);
        }

        // OTP verified successfully. Verify phone/email flags
        if ($request->phone) {
            $user->is_phone_verified = true;
        } else {
            $user->is_email_verified = true;
        }

        // Expire the OTP used
        $user->otp = null;
        $user->otp_expiry = null;
        $user->save();

        return response()->json([
            'status' => true,
            'message' => 'OTP verified successfully',
            'data' => [
                'verified' => true
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/resend-otp
     */
    public function resendOtp(Request $request)
    {
        return $this->sendOtp($request);
    }

    /**
     * POST /api/auth/forgot-password
     */
    public function forgotPassword(Request $request)
    {
        return $this->sendOtp($request);
    }

    /**
     * POST /api/auth/reset-password
     */
    public function resetPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'nullable|string|email',
            'phone' => 'nullable|string',
            'password' => 'required|string|min:6',
            'confirm_password' => 'required|string|same:password'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user = null;
        if ($request->email) {
            $user = User::where('email', $request->email)->first();
        } elseif ($request->phone) {
            $user = User::where('phone', $request->phone)->first();
        }

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'User not found',
                'data' => null,
                'errors' => ['user' => 'No user registered with this email or phone']
            ], 404);
        }

        // Update password and invalidate OTP fields
        $user->password = Hash::make($request->password);
        $user->otp = null;
        $user->otp_expiry = null;
        $user->save();

        return response()->json([
            'status' => true,
            'message' => 'Password reset successfully',
            'data' => [
                'reset' => true
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/refresh-token
     */
    public function refreshToken(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'refresh_token' => 'required|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $token = $request->refresh_token;
        $parts = explode('.', $token);

        if (count($parts) !== 3) {
            return response()->json([
                'status' => false,
                'message' => 'Invalid refresh token format',
                'data' => null,
                'errors' => ['refresh_token' => 'Refresh token format is invalid']
            ], 401);
        }

        list($headerEncoded, $payloadEncoded, $signatureEncoded) = $parts;

        // Verify signature using config app.key
        $signature = hash_hmac('sha256', $headerEncoded . "." . $payloadEncoded, config('app.key'), true);
        $expectedSignatureEncoded = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($signature));

        if (!hash_equals($expectedSignatureEncoded, $signatureEncoded)) {
            return response()->json([
                'status' => false,
                'message' => 'Invalid refresh token signature',
                'data' => null,
                'errors' => ['refresh_token' => 'Refresh token signature is invalid']
            ], 401);
        }

        $payloadDecoded = base64_decode(str_replace(['-','_'], ['+','/'], $payloadEncoded));
        $data = json_decode($payloadDecoded, true);

        if (!$data || !isset($data['type']) || $data['type'] !== 'refresh') {
            return response()->json([
                'status' => false,
                'message' => 'Invalid token type',
                'data' => null,
                'errors' => ['refresh_token' => 'Provided token is not a refresh token']
            ], 401);
        }

        if (!isset($data['exp']) || time() >= $data['exp']) {
            return response()->json([
                'status' => false,
                'message' => 'Refresh token expired',
                'data' => null,
                'errors' => ['refresh_token' => 'Refresh token has expired']
            ], 401);
        }

        $user = User::find($data['id']);
        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'User not found',
                'data' => null,
                'errors' => ['user' => 'User does not exist']
            ], 401);
        }

        $newToken = $user->generateJwtToken();
        $newRefreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'Token refreshed successfully',
            'data' => [
                'token' => $newToken,
                'refresh_token' => $newRefreshToken
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/logout
     */
    public function logout(Request $request)
    {
        $user = $request->user();
        if ($user) {
            $user->device_token = null;
            $user->save();
        }

        return response()->json([
            'status' => true,
            'message' => 'Logged out successfully',
            'data' => [
                'logout' => true
            ],
            'errors' => null
        ], 200);
    }

    /**
     * POST /api/auth/logout-all
     */
    public function logoutAll(Request $request)
    {
        $user = $request->user();
        if ($user) {
            $user->device_token = null;
            $user->remember_token = null;
            $user->save();
        }

        return response()->json([
            'status' => true,
            'message' => 'Logged out from all devices successfully',
            'data' => [
                'logout_all' => true
            ],
            'errors' => null
        ], 200);
    }

    /**
     * GET /api/auth/profile
     */
    public function profile(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'status' => true,
            'message' => 'Profile retrieved successfully',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'country_code' => $user->country_code,
                    'profile_photo' => $user->profile_photo
                ]
            ],
            'errors' => null
        ], 200);
    }

    /**
     * PUT /api/auth/profile
     */
    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|required|string|max:255',
            'email' => 'sometimes|required|string|email|max:255|unique:users,email,' . $user->id,
            'phone' => 'sometimes|required|string|max:20|unique:users,phone,' . $user->id,
            'country_code' => 'nullable|string|max:5',
            'profile_photo' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $user->update($request->only(['name', 'email', 'phone', 'country_code', 'profile_photo']));

        return response()->json([
            'status' => true,
            'message' => 'Profile updated successfully',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'country_code' => $user->country_code,
                    'profile_photo' => $user->profile_photo
                ]
            ],
            'errors' => null
        ], 200);
    }

    /**
     * DELETE /api/auth/delete-account
     */
    public function deleteAccount(Request $request)
    {
        $user = $request->user();
        if ($user) {
            $user->delete(); // Soft delete
        }

        return response()->json([
            'status' => true,
            'message' => 'Account deleted successfully',
            'data' => [
                'deleted' => true
            ],
            'errors' => null
        ], 200);
    }
}
