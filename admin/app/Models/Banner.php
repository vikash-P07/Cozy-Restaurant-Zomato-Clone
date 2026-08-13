<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Banner extends Model
{
    protected $fillable = [
        'title',
        'image_url',
        'link_type',
        'link_value',
        'display_location',
        'start_date',
        'end_date',
        'is_active',
        'priority_order'
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'priority_order' => 'integer',
        'start_date' => 'date',
        'end_date' => 'date'
    ];
}
