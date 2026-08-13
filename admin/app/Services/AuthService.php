<?php

namespace App\Services;

use App\Repositories\Interfaces\UserRepositoryInterface;
use App\Repositories\Interfaces\UserSessionRepositoryInterface;
use App\Helpers\JwtHelper;
use App\Models\User;
use App\Models\Device;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use Exception;

class AuthService
{
    private UserRepositoryInterface $userRepo;
    private UserSessionRepositoryInterface $sessionRepo;

    public function __construct(
        UserRepositoryInterface $userRepo,
        UserSessionRepositoryInterface $sessionRepo
    ) {
        $this->userRepo = $userRepo;
        $this->sessionRepo = $sessionRepo;
    }

    public function register(array $data): User
    {
        return DB::transaction(function () use ($data) {
            $data['password'] = Hash::make($data['password']);
            $data['status'] = 'active';
            $user = $this->userRepo->create($data);

            // Assign default role (e.g. customer)
            $user->roles()->syncWithoutDetaching([3]); // 3 = Customer (or custom default)

            return $user;
        });
    }

    public function login(string $emailOrPhone, string $password, array $deviceInfo = []): array
    {
        $user = str_contains($emailOrPhone, '@') 
            ? $this->userRepo->findByEmail($emailOrPhone)
            : $this->userRepo->findByPhone($emailOrPhone);

        if (!$user || !Hash::check($password, $user->password)) {
            throw new Exception('Invalid email/phone or password');
        }

        if ($user->status !== 'active') {
            throw new Exception("Account is inactive");
        }

        return $this->generateUserSession($user, $deviceInfo);
    }

    public function generateUserSession(User $user, array $deviceInfo = []): array
    {
        $accessToken = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        // Save session in database
        $this->sessionRepo->create([
            'user_id' => $user->id,
            'token' => $accessToken,
            'refresh_token' => $refreshToken,
            'ip_address' => request()->ip(),
            'user_agent' => request()->userAgent(),
            'expires_at' => now()->addDays(30),
            'is_revoked' => false,
        ]);

        // Register device if token exists
        if (!empty($deviceInfo['device_token'])) {
            Device::updateOrCreate(
                ['device_token' => $deviceInfo['device_token']],
                [
                    'user_id' => $user->id,
                    'platform' => $deviceInfo['platform'] ?? null,
                    'device_id' => $deviceInfo['device_id'] ?? null,
                    'model' => $deviceInfo['model'] ?? null,
                    'os_version' => $deviceInfo['os_version'] ?? null,
                    'app_version' => $deviceInfo['app_version'] ?? null,
                    'is_active' => true,
                ]
            );
        }

        return [
            'user' => $user,
            'access_token' => $accessToken,
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
            'expires_in' => 3600,
        ];
    }

    public function refresh(string $refreshToken): array
    {
        $session = $this->sessionRepo->findByRefreshToken($refreshToken);
        if (!$session || $session->is_revoked || $session->expires_at->isPast()) {
            throw new Exception('Invalid or expired refresh token');
        }

        $user = $session->user;
        if (!$user || $user->status !== 'active') {
            throw new Exception('User not active');
        }

        // Token Rotation: Revoke old session
        $session->update(['is_revoked' => true]);

        // Generate new session
        return $this->generateUserSession($user);
    }

    public function logout(string $token): void
    {
        $this->sessionRepo->revokeSession($token);
    }

    public function logoutAll(int $userId): void
    {
        $this->sessionRepo->revokeAllUserSessions($userId);
    }

    public function socialLogin(string $provider, string $socialId, string $email, string $name, array $deviceInfo = []): array
    {
        $user = $this->userRepo->findBySocialId($provider, $socialId);

        if (!$user) {
            // Check if user exists with email
            $user = $this->userRepo->findByEmail($email);

            if ($user) {
                // Link account
                if ($provider === 'google') {
                    $user->update(['google_id' => $socialId]);
                } elseif ($provider === 'apple') {
                    $user->update(['apple_id' => $socialId]);
                }
            } else {
                // Register new user
                $user = DB::transaction(function () use ($provider, $socialId, $email, $name) {
                    $u = $this->userRepo->create([
                        'name' => $name,
                        'email' => $email,
                        'google_id' => $provider === 'google' ? $socialId : null,
                        'apple_id' => $provider === 'apple' ? $socialId : null,
                        'status' => 'active',
                        'login_provider' => $provider,
                    ]);
                    $u->roles()->syncWithoutDetaching([3]); // Default to Customer
                    return $u;
                });
            }
        }

        return $this->generateUserSession($user, $deviceInfo);
    }
}
