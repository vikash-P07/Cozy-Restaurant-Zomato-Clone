<?php

namespace App\Repositories\Eloquent;

use App\Models\Country;
use App\Models\State;
use App\Models\City;
use App\Repositories\Interfaces\CountryRepositoryInterface;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\Cache;

class CountryRepository extends BaseRepository implements CountryRepositoryInterface
{
    public function __construct(Country $model)
    {
        parent::__construct($model);
    }

    public function getActiveCountries(): Collection
    {
        return Cache::remember('active_countries', 3600, function () {
            return $this->model->where('is_active', true)->get();
        });
    }

    public function getStatesByCountry(int $countryId): Collection
    {
        return Cache::remember("states_country_{$countryId}", 3600, function () use ($countryId) {
            return State::where('country_id', $countryId)->where('is_active', true)->get();
        });
    }

    public function getCitiesByState(int $stateId): Collection
    {
        return Cache::remember("cities_state_{$stateId}", 3600, function () use ($stateId) {
            return City::where('state_id', $stateId)->where('is_active', true)->get();
        });
    }
}
