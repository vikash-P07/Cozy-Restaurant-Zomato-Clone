<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RestaurantSetting extends Model
{
    protected $fillable = [
        'restaurant_id',
        'accept_orders',
        'auto_accept',
        'notifications_enabled',
        'language',
        'dark_mode'
    ];

    protected $casts = [
        'accept_orders' => 'boolean',
        'auto_accept' => 'boolean',
        'notifications_enabled' => 'boolean',
        'dark_mode' => 'boolean'
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class);
    }
}
