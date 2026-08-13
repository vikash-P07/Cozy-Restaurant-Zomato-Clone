<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\RegisterRequest;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\SendOtpRequest;
use App\Http\Requests\VerifyOtpRequest;
use App\Http\Requests\ResetPasswordRequest;
use App\Http\Resources\UserResource;
use App\Services\AuthService;
use App\Services\OtpService;
use App\Traits\ApiResponseFormatter;
use App\DTOs\RegisterDTO;
use App\DTOs\LoginDTO;
use App\DTOs\ResetPasswordDTO;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Exception;

class AuthApiController extends Controller
{
    use ApiResponseFormatter;

    private AuthService $authService;
    private OtpService $otpService;

    public function __construct(AuthService $authService, OtpService $otpService)
    {
        $this->authService = $authService;
        $this->otpService = $otpService;
    }

    public function register(RegisterRequest $request)
    {
        try {
            $dto = new RegisterDTO($request->validated());
            $user = $this->authService->register($dto->toArray());
            
            $session = $this->authService->generateUserSession($user, [
                'device_token' => $request->device_token,
                'platform' => $request->platform,
            ]);

            return $this->successResponse([
                'user' => new UserResource($user),
                'token' => $session['access_token'],
                'access_token' => $session['access_token'],
                'refresh_token' => $session['refresh_token'],
                'token_type' => 'Bearer',
                'expires_in' => $session['expires_in'],
            ], 'Registration completed successfully', 201);
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }

    public function login(LoginRequest $request)
    {
        try {
            $dto = new LoginDTO($request->validated());
            $session = $this->authService->login($dto->emailOrPhone, $dto->password, $dto->deviceInfo);

            return $this->successResponse([
                'user' => new UserResource($session['user']),
                'token' => $session['access_token'],
                'access_token' => $session['access_token'],
                'refresh_token' => $session['refresh_token'],
                'token_type' => 'Bearer',
                'expires_in' => $session['expires_in'],
            ], 'Logged in successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 401);
        }
    }

    public function google(Request $request)
    {
        $request->validate([
            'id_token' => 'nullable|string',
            'google_id' => 'nullable|string',
            'email' => 'required|email',
            'name' => 'required|string',
            'device_token' => 'nullable|string',
        ]);

        $googleId = $request->google_id ?? $request->id_token;

        if (empty($googleId)) {
            return $this->errorResponse('The google_id or id_token field is required.', 422);
        }

        try {
            $session = $this->authService->socialLogin(
                'google', 
                $googleId, 
                $request->email, 
                $request->name,
                $request->only(['device_token', 'platform', 'device_id'])
            );

            return $this->successResponse([
                'user' => new UserResource($session['user']),
                'token' => $session['access_token'],
                'access_token' => $session['access_token'],
                'refresh_token' => $session['refresh_token'],
                'token_type' => 'Bearer',
                'expires_in' => $session['expires_in'],
            ], 'Logged in with Google successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }

    public function apple(Request $request)
    {
        $request->validate([
            'id_token' => 'nullable|string',
            'apple_id' => 'nullable|string',
            'email' => 'required|email',
            'name' => 'required|string',
            'device_token' => 'nullable|string',
        ]);

        $appleId = $request->apple_id ?? $request->id_token;

        if (empty($appleId)) {
            return $this->errorResponse('The apple_id or id_token field is required.', 422);
        }

        try {
            $session = $this->authService->socialLogin(
                'apple', 
                $appleId, 
                $request->email, 
                $request->name,
                $request->only(['device_token', 'platform', 'device_id'])
            );

            return $this->successResponse([
                'user' => new UserResource($session['user']),
                'token' => $session['access_token'],
                'access_token' => $session['access_token'],
                'refresh_token' => $session['refresh_token'],
                'token_type' => 'Bearer',
                'expires_in' => $session['expires_in'],
            ], 'Logged in with Apple successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }

    public function sendOtp(SendOtpRequest $request)
    {
        try {
            $otp = $this->otpService->sendOtp($request->phone, $request->type ?? 'email');
            return $this->successResponse(['otp_preview_local_only' => $otp], 'Verification code dispatched successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }

    public function verifyOtp(VerifyOtpRequest $request)
    {
        $verified = $this->otpService->verifyOtp($request->phone, $request->otp);
        if ($verified) {
            return $this->successResponse(null, 'OTP verified successfully');
        }
        return $this->errorResponse('Invalid or expired OTP', 422);
    }

    public function refresh(Request $request)
    {
        $request->validate(['refresh_token' => 'required|string']);

        try {
            $session = $this->authService->refresh($request->refresh_token);
            return $this->successResponse([
                'access_token'  => $session['access_token'],
                'refresh_token' => $session['refresh_token'],
                'token_type'    => 'Bearer',
                'expires_in'    => $session['expires_in'],
            ], 'Token rotated successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 401);
        }
    }

    // Alias for route naming consistency
    public function refreshToken(Request $request)
    {
        return $this->refresh($request);
    }

    public function logout(Request $request)
    {
        $authHeader = $request->header('Authorization');
        if ($authHeader && str_starts_with($authHeader, 'Bearer ')) {
            $token = substr($authHeader, 7);
            $this->authService->logout($token);
        }
        return $this->successResponse(null, 'Logged out successfully');
    }

    public function logoutAll(Request $request)
    {
        $user = auth()->user();
        if ($user) {
            $this->authService->logoutAll($user->id);
        }
        return $this->successResponse(null, 'Logged out from all devices successfully');
    }

    public function forgotPassword(Request $request)
    {
        $request->validate(['email_or_phone' => 'required|string']);
        $target = $request->email_or_phone;
        $type = str_contains($target, '@') ? 'email' : 'sms';

        try {
            $this->otpService->sendOtp($target, $type);
            return $this->successResponse(null, 'Reset OTP dispatched successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }

    public function resetPassword(ResetPasswordRequest $request)
    {
        $verified = $this->otpService->verifyOtp($request->phone, $request->otp);
        if (!$verified) {
            return $this->errorResponse('Invalid or expired OTP', 422);
        }

        $user = str_contains($request->phone, '@')
            ? User::where('email', $request->phone)->first()
            : User::where('phone', $request->phone)->first();

        if (!$user) {
            return $this->errorResponse('User not found', 404);
        }

        $user->update(['password' => Hash::make($request->password)]);
        return $this->successResponse(null, 'Password reset successfully');
    }

    public function deleteAccount(Request $request)
    {
        $user = auth()->user();
        if ($user) {
            $user->delete();
        }
        return $this->successResponse(null, 'Account deleted successfully');
    }
}
