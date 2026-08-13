<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Repositories\Interfaces\CountryRepositoryInterface;
use App\Http\Resources\CountryResource;
use App\Http\Resources\StateResource;
use App\Http\Resources\CityResource;
use App\Http\Resources\LanguageResource;
use App\Models\Language;
use App\Traits\ApiResponseFormatter;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

class LocationApiController extends Controller
{
    use ApiResponseFormatter;

    private CountryRepositoryInterface $countryRepo;

    public function __construct(CountryRepositoryInterface $countryRepo)
    {
        $this->countryRepo = $countryRepo;
    }

    public function countries()
    {
        $countries = $this->countryRepo->getActiveCountries();
        return $this->successResponse(CountryResource::collection($countries), 'Countries retrieved successfully');
    }

    public function states($id)
    {
        $states = $this->countryRepo->getStatesByCountry($id);
        return $this->successResponse(StateResource::collection($states), 'States retrieved successfully');
    }

    public function cities($id)
    {
        $cities = $this->countryRepo->getCitiesByState($id);
        return $this->successResponse(CityResource::collection($cities), 'Cities retrieved successfully');
    }

    public function languages()
    {
        $languages = Cache::remember('active_languages', 3600, function () {
            return Language::where('is_active', true)->get();
        });

        return $this->successResponse(LanguageResource::collection($languages), 'Languages retrieved successfully');
    }
}
