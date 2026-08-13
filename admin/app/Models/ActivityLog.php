<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityLog extends Model
{
    protected $fillable = ['user_id', 'user_name', 'action', 'description', 'ip_address'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public static function log($action, $description = null)
    {
        self::create([
            'user_id' => auth()->id(),
            'user_name' => auth()->user() ? auth()->user()->name : 'System/Guest',
            'action' => $action,
            'description' => $description,
            'ip_address' => request()->ip()
        ]);
    }
}
