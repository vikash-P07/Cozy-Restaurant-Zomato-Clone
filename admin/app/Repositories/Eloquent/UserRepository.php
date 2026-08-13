<?php

namespace App\Repositories\Eloquent;

use App\Models\User;
use App\Repositories\Interfaces\UserRepositoryInterface;

class UserRepository extends BaseRepository implements UserRepositoryInterface
{
    public function __construct(User $model)
    {
        parent::__construct($model);
    }

    public function findByEmail(string $email): ?User
    {
        return $this->model->where('email', $email)->first();
    }

    public function findByPhone(string $phone): ?User
    {
        return $this->model->where('phone', $phone)->first();
    }

    public function findBySocialId(string $provider, string $socialId): ?User
    {
        if ($provider === 'google') {
            return $this->model->where('google_id', $socialId)->first();
        } elseif ($provider === 'apple') {
            return $this->model->where('apple_id', $socialId)->first();
        }
        return null;
    }
}
