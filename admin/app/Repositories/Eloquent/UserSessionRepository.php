<?php

namespace App\Repositories\Eloquent;

use App\Models\UserSession;
use App\Repositories\Interfaces\UserSessionRepositoryInterface;

class UserSessionRepository extends BaseRepository implements UserSessionRepositoryInterface
{
    public function __construct(UserSession $model)
    {
        parent::__construct($model);
    }

    public function findSession(string $token): ?UserSession
    {
        return $this->model->where('token', $token)->where('is_revoked', false)->first();
    }

    public function findByRefreshToken(string $refreshToken): ?UserSession
    {
        return $this->model->where('refresh_token', $refreshToken)->where('is_revoked', false)->first();
    }

    public function revokeSession(string $token): bool
    {
        return $this->model->where('token', $token)->update(['is_revoked' => true]);
    }

    public function revokeAllUserSessions(int $userId): bool
    {
        return $this->model->where('user_id', $userId)->update(['is_revoked' => true]);
    }
}
