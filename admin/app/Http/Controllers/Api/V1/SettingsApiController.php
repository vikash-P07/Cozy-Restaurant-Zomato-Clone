<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Repositories\Interfaces\AppSettingRepositoryInterface;
use App\Http\Resources\AppSettingResource;
use App\Traits\ApiResponseFormatter;
use Illuminate\Http\Request;

class SettingsApiController extends Controller
{
    use ApiResponseFormatter;

    private AppSettingRepositoryInterface $settingRepo;

    public function __construct(AppSettingRepositoryInterface $settingRepo)
    {
        $this->settingRepo = $settingRepo;
    }

    public function index(Request $request)
    {
        $group = $request->query('group');
        if ($group) {
            $settings = $this->settingRepo->getByGroup($group);
        } else {
            $settings = $this->settingRepo->all();
        }

        return $this->successResponse(AppSettingResource::collection($settings), 'Settings retrieved successfully');
    }

    public function show($key)
    {
        $setting = $this->settingRepo->getByKey($key);
        if (!$setting) {
            return $this->errorResponse('Setting not found', 404);
        }
        return $this->successResponse(new AppSettingResource($setting), 'Setting retrieved successfully');
    }

    public function version()
    {
        $minAndroid     = $this->settingRepo->getByKey('min_android_version')?->value ?? '1.0.0';
        $minIos         = $this->settingRepo->getByKey('min_ios_version')?->value ?? '1.0.0';
        $latestAndroid  = $this->settingRepo->getByKey('latest_android_version')?->value ?? '1.0.0';
        $latestIos      = $this->settingRepo->getByKey('latest_ios_version')?->value ?? '1.0.0';

        return $this->successResponse([
            'min_android_version'    => $minAndroid,
            'min_ios_version'        => $minIos,
            'latest_android_version' => $latestAndroid,
            'latest_ios_version'     => $latestIos,
            'force_update'           => false,
        ], 'Version details retrieved successfully');
    }

    public function storeOrUpdate(Request $request)
    {
        $request->validate([
            'settings'           => 'required|array',
            'settings.*.key'     => 'required|string',
            'settings.*.value'   => 'nullable',
            'settings.*.group'   => 'nullable|string',
        ]);

        foreach ($request->input('settings') as $item) {
            \App\Models\AppSetting::updateOrCreate(
                ['key' => $item['key']],
                [
                    'value' => is_array($item['value']) ? json_encode($item['value']) : (string)($item['value'] ?? ''),
                    'group' => $item['group'] ?? 'general',
                ]
            );
        }

        return $this->successResponse(null, 'System settings updated successfully');
    }
}
