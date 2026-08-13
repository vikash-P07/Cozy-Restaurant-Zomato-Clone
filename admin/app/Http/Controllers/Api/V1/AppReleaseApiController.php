<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\AppRelease;
use Illuminate\Http\Request;

class AppReleaseApiController extends Controller
{
    public function checkVersion(Request $request)
    {
        $request->validate([
            'app_type' => 'required|in:customer,restaurant,delivery',
            'version_code' => 'required|integer',
        ]);

        $appType = $request->query('app_type');
        $userVersionCode = (int) $request->query('version_code');

        // Find the current live release
        $liveRelease = AppRelease::where('app_type', $appType)
            ->where('is_live', true)
            ->first();

        if (!$liveRelease) {
            return response()->json([
                'status' => 'success',
                'update_status' => 'up_to_date',
                'message' => 'No active release configured.',
            ]);
        }

        // Determine update status
        $updateStatus = 'up_to_date';
        
        if ($userVersionCode < $liveRelease->min_supported_code) {
            $updateStatus = 'force_update';
        } elseif ($userVersionCode < $liveRelease->version_code) {
            // Check if force update was flag-enabled on the live release
            if ($liveRelease->is_force_update) {
                $updateStatus = 'force_update';
            } else {
                $updateStatus = 'optional_update';
            }
        }

        // Generate download URL
        $downloadFilename = $appType === 'restaurant' ? 'vender.apk' : $appType . '.apk';
        $downloadUrl = url('/downloads/' . $downloadFilename);

        return response()->json([
            'status' => 'success',
            'update_status' => $updateStatus,
            'current_version' => [
                'version_name' => $liveRelease->version_name,
                'version_code' => $liveRelease->version_code,
                'build_number' => $liveRelease->build_number,
                'release_notes' => $liveRelease->release_notes,
                'min_supported_version' => $liveRelease->min_supported_version,
                'min_supported_code' => $liveRelease->min_supported_code,
                'app_icon_url' => $liveRelease->app_icon_path ? url($liveRelease->app_icon_path) : null,
                'play_store_url' => $liveRelease->play_store_url,
                'is_download_enabled' => $liveRelease->is_download_enabled,
                'download_url' => $downloadUrl,
                'release_date' => $liveRelease->created_at->toDateString(),
            ]
        ]);
    }
}
