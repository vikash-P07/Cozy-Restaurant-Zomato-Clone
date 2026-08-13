<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserSetting extends Model
{
    protected $fillable = [
        'user_id',
        'notification_preferences',
        'language',
        'dark_mode',
        'location_permission',
        'biometric_login',
        'privacy_settings',
    ];

    protected $casts = [
        'dark_mode' => 'boolean',
        'location_permission' => 'boolean',
        'biometric_login' => 'boolean',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
