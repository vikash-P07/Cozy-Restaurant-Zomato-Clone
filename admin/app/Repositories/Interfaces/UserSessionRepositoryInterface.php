<?php

namespace App\Repositories\Interfaces;

use App\Models\UserSession;

interface UserSessionRepositoryInterface extends BaseRepositoryInterface
{
    public function findSession(string $token): ?UserSession;

    public function findByRefreshToken(string $refreshToken): ?UserSession;

    public function revokeSession(string $token): bool;

    public function revokeAllUserSessions(int $userId): bool;
}
