<?php

namespace App\Http\Controllers;

use App\Models\AppRelease;
use App\Models\AppDownloadLog;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class AppReleaseController extends Controller
{
    public function index()
    {
        $releases = AppRelease::orderBy('created_at', 'desc')->get();
        
        // Group releases by type
        $customerReleases = $releases->where('app_type', 'customer');
        $venderReleases = $releases->where('app_type', 'restaurant');
        $deliveryReleases = $releases->where('app_type', 'delivery');

        // Analytics data
        $analytics = $this->getAnalyticsData();

        return view('admin.apk_management', compact(
            'customerReleases', 
            'venderReleases', 
            'deliveryReleases', 
            'analytics'
        ));
    }

    public function store(Request $request)
    {
        $request->validate([
            'app_type' => 'required|in:customer,restaurant,delivery',
            'version_name' => 'required|string',
            'version_code' => 'required|integer',
            'build_number' => 'nullable|string',
            'release_notes' => 'nullable|string',
            'min_supported_version' => 'required|string',
            'min_supported_code' => 'required|integer',
            'apk_file' => 'nullable|file|mimes:zip,bin,apk,aab|max:153600', // 150MB limit
            'play_store_url' => 'nullable|url',
            'app_icon' => 'nullable|image|max:2048', // 2MB limit
        ]);

        $releaseData = $request->only([
            'app_type',
            'version_name',
            'version_code',
            'build_number',
            'release_notes',
            'min_supported_version',
            'min_supported_code',
            'play_store_url',
        ]);

        // Process APK/AAB File
        if ($request->hasFile('apk_file')) {
            $file = $request->file('apk_file');
            $fileName = $request->app_type . '_' . $request->version_code . '_' . time() . '.' . $file->getClientOriginalExtension();
            $path = $file->storeAs('releases', $fileName, 'public');
            $releaseData['file_path'] = '/storage/' . $path;
        }

        // Process App Icon
        if ($request->hasFile('app_icon')) {
            $icon = $request->file('app_icon');
            $iconName = $request->app_type . '_icon_' . time() . '.' . $icon->getClientOriginalExtension();
            $iconPath = $icon->storeAs('icons', $iconName, 'public');
            $releaseData['app_icon_path'] = '/storage/' . $iconPath;
        }

        // Flags
        $releaseData['is_force_update'] = $request->has('is_force_update');
        $releaseData['is_optional_update'] = !$releaseData['is_force_update'] && $request->has('is_optional_update');
        $releaseData['is_download_enabled'] = $request->has('is_download_enabled');
        
        // If this is the first release of this type, make it live by default
        $existingCount = AppRelease::where('app_type', $request->app_type)->count();
        if ($existingCount === 0) {
            $releaseData['is_live'] = true;
        }

        AppRelease::create($releaseData);

        return redirect()->back()->with('success', 'App release version added successfully.');
    }

    public function toggleLive($id)
    {
        $release = AppRelease::findOrFail($id);
        
        // Deactivate all other releases of the same type
        AppRelease::where('app_type', $release->app_type)
            ->where('id', '!=', $release->id)
            ->update(['is_live' => false]);

        $release->is_live = true;
        $release->save();

        return redirect()->back()->with('success', 'App version set to LIVE successfully.');
    }

    public function toggleDownloadStatus($id)
    {
        $release = AppRelease::findOrFail($id);
        $release->is_download_enabled = !$release->is_download_enabled;
        $release->save();

        $status = $release->is_download_enabled ? 'enabled' : 'disabled';
        return redirect()->back()->with('success', "Downloads for this version have been {$status}.");
    }

    public function destroy($id)
    {
        $release = AppRelease::findOrFail($id);
        
        // Delete physical files
        if ($release->file_path) {
            $relativePath = str_replace('/storage/', '', $release->file_path);
            Storage::disk('public')->delete($relativePath);
        }

        if ($release->app_icon_path) {
            $relativeIconPath = str_replace('/storage/', '', $release->app_icon_path);
            Storage::disk('public')->delete($relativeIconPath);
        }

        $wasLive = $release->is_live;
        $appType = $release->app_type;

        $release->delete();

        // If the deleted version was live, set the latest remaining version as live
        if ($wasLive) {
            $latest = AppRelease::where('app_type', $appType)
                ->orderBy('version_code', 'desc')
                ->first();
            if ($latest) {
                $latest->is_live = true;
                $latest->save();
            }
        }

        return redirect()->back()->with('success', 'Release deleted successfully.');
    }

    // Public download logic
    public function downloadCustomerApk(Request $request) { return $this->handlePublicDownload('customer', $request); }
    public function downloadVenderApk(Request $request) { return $this->handlePublicDownload('restaurant', $request); }
    public function downloadDeliveryApk(Request $request) { return $this->handlePublicDownload('delivery', $request); }

    private function handlePublicDownload($appType, Request $request)
    {
        $liveRelease = AppRelease::where('app_type', $appType)
            ->where('is_live', true)
            ->first();

        if (!$liveRelease) {
            return abort(404, "No live release available for this app.");
        }

        if (!$liveRelease->is_download_enabled && !$liveRelease->play_store_url) {
            return response("Downloads for this app are currently disabled by the Administrator.", 403);
        }

        // Log download analytics
        AppDownloadLog::create([
            'app_release_id' => $liveRelease->id,
            'ip_address' => $request->ip(),
            'user_agent' => $request->userAgent(),
            'created_at' => Carbon::now(),
        ]);

        // Increment count
        $liveRelease->increment('downloads_count');

        // Redirect to Play Store if configured
        if ($liveRelease->play_store_url) {
            return redirect()->away($liveRelease->play_store_url);
        }

        // Serve direct APK file
        if ($liveRelease->file_path) {
            $filePath = public_path($liveRelease->file_path);
            if (file_exists($filePath)) {
                return response()->download($filePath);
            }
            
            // Try storage path
            $storageRelative = str_replace('/storage/', '', $liveRelease->file_path);
            if (Storage::disk('public')->exists($storageRelative)) {
                return Storage::disk('public')->download($storageRelative);
            }
        }

        return abort(404, "Apk file not found on server.");
    }

    private function getAnalyticsData()
    {
        $now = Carbon::now();
        
        $totalDownloads = AppDownloadLog::count();
        $todayDownloads = AppDownloadLog::whereDate('created_at', Carbon::today())->count();
        $weeklyDownloads = AppDownloadLog::where('created_at', '>=', Carbon::now()->subDays(7))->count();
        $monthlyDownloads = AppDownloadLog::where('created_at', '>=', Carbon::now()->subDays(30))->count();

        // Downloads by app type
        $appStats = DB::table('app_releases')
            ->join('app_download_logs', 'app_releases.id', '=', 'app_download_logs.app_release_id')
            ->select('app_releases.app_type', DB::raw('count(*) as count'))
            ->groupBy('app_releases.app_type')
            ->pluck('count', 'app_type')
            ->toArray();

        // Downloads by version
        $versionStats = DB::table('app_releases')
            ->join('app_download_logs', 'app_releases.id', '=', 'app_download_logs.app_release_id')
            ->select('app_releases.app_type', 'app_releases.version_name', DB::raw('count(*) as count'))
            ->groupBy('app_releases.app_type', 'app_releases.version_name')
            ->orderBy('count', 'desc')
            ->take(10)
            ->get();

        // Unique device downloads (based on IP)
        $uniqueDownloads = AppDownloadLog::distinct('ip_address')->count();

        return [
            'total' => $totalDownloads,
            'today' => $todayDownloads,
            'weekly' => $weeklyDownloads,
            'monthly' => $monthlyDownloads,
            'unique' => $uniqueDownloads,
            'app_stats' => $appStats,
            'version_stats' => $versionStats,
        ];
    }
}
