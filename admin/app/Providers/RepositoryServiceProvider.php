<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use App\Repositories\Interfaces\UserRepositoryInterface;
use App\Repositories\Eloquent\UserRepository;
use App\Repositories\Interfaces\CountryRepositoryInterface;
use App\Repositories\Eloquent\CountryRepository;
use App\Repositories\Interfaces\UserSessionRepositoryInterface;
use App\Repositories\Eloquent\UserSessionRepository;
use App\Repositories\Interfaces\AppSettingRepositoryInterface;
use App\Repositories\Eloquent\AppSettingRepository;

class RepositoryServiceProvider extends ServiceProvider
{
    /**
     * Register services.
     */
    public function register(): void
    {
        $this->app->bind(UserRepositoryInterface::class, UserRepository::class);
        $this->app->bind(CountryRepositoryInterface::class, CountryRepository::class);
        $this->app->bind(UserSessionRepositoryInterface::class, UserSessionRepository::class);
        $this->app->bind(AppSettingRepositoryInterface::class, AppSettingRepository::class);
    }

    /**
     * Bootstrap services.
     */
    public function boot(): void
    {
        //
    }
}
