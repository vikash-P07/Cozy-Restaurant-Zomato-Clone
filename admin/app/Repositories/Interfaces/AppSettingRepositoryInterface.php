<?php

namespace App\Repositories\Interfaces;

use App\Models\AppSetting;
use Illuminate\Database\Eloquent\Collection;

interface AppSettingRepositoryInterface extends BaseRepositoryInterface
{
    public function getByKey(string $key): ?AppSetting;

    public function getByGroup(string $group): Collection;
}
