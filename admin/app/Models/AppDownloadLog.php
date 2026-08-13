<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AppDownloadLog extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'app_release_id',
        'ip_address',
        'user_agent',
        'created_at',
    ];

    protected $casts = [
        'created_at' => 'datetime',
    ];

    public function appRelease(): BelongsTo
    {
        return $this->belongsTo(AppRelease::class);
    }
}
