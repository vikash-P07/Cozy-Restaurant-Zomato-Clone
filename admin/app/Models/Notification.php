<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Notification extends Model
{
    protected $fillable = [
        'title',
        'message',
        'image_url',
        'target_audience',
        'target_filter',
        'scheduled_at',
        'status',
        'sent_count',
        'created_by'
    ];

    protected $casts = [
        'scheduled_at' => 'datetime',
        'sent_count' => 'integer'
    ];
}
