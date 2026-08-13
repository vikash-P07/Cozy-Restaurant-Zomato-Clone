<?php

namespace App\Repositories\Interfaces;

use Illuminate\Database\Eloquent\Collection;

interface CountryRepositoryInterface extends BaseRepositoryInterface
{
    public function getActiveCountries(): Collection;

    public function getStatesByCountry(int $countryId): Collection;

    public function getCitiesByState(int $stateId): Collection;
}
