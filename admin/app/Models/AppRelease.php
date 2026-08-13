<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class AppRelease extends Model
{
    protected $fillable = [
        'app_type',
        'version_name',
        'version_code',
        'build_number',
        'release_notes',
        'min_supported_version',
        'min_supported_code',
        'file_path',
        'play_store_url',
        'app_icon_path',
        'is_live',
        'is_download_enabled',
        'is_force_update',
        'is_optional_update',
        'downloads_count',
    ];

    protected $casts = [
        'is_live' => 'boolean',
        'is_download_enabled' => 'boolean',
        'is_force_update' => 'boolean',
        'is_optional_update' => 'boolean',
        'downloads_count' => 'integer',
        'version_code' => 'integer',
        'min_supported_code' => 'integer',
    ];

    public function downloadLogs(): HasMany
    {
        return $this->hasMany(AppDownloadLog::class);
    }
}
