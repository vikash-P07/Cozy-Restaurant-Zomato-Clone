<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Traits\ApiResponseFormatter;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Redis;
use Illuminate\Support\Facades\Log;
use Exception;

class SystemApiController extends Controller
{
    use ApiResponseFormatter;

    public function health()
    {
        $dbStatus = 'disconnected';
        $redisStatus = 'disconnected';

        // 1. Verify DB Connection
        try {
            DB::connection()->getPdo();
            $dbStatus = 'connected';
        } catch (Exception $e) {
            Log::error('Healthcheck DB error: ' . $e->getMessage());
        }

        // 2. Verify Redis Connection
        try {
            Redis::connection()->ping();
            $redisStatus = 'connected';
        } catch (Exception $e) {
            Log::error('Healthcheck Redis error: ' . $e->getMessage());
        }

        $healthy = ($dbStatus === 'connected');

        return $this->successResponse([
            'services' => [
                'database' => $dbStatus,
                'redis' => $redisStatus,
            ],
            'system_healthy' => $healthy,
            'app_environment' => config('app.env'),
            'maintenance_mode' => app()->isDownForMaintenance(),
        ], $healthy ? 'System is healthy' : 'System degraded', $healthy ? 200 : 500);
    }
}
