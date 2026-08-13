<?php

namespace App\Repositories\Eloquent;

use App\Models\AppSetting;
use App\Repositories\Interfaces\AppSettingRepositoryInterface;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\Cache;

class AppSettingRepository extends BaseRepository implements AppSettingRepositoryInterface
{
    public function __construct(AppSetting $model)
    {
        parent::__construct($model);
    }

    public function getByKey(string $key): ?AppSetting
    {
        return Cache::remember("setting_key_{$key}", 3600, function () use ($key) {
            return $this->model->where('key', $key)->first();
        });
    }

    public function getByGroup(string $group): Collection
    {
        return Cache::remember("setting_group_{$group}", 3600, function () use ($group) {
            return $this->model->where('group', $group)->get();
        });
    }
}
