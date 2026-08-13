<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RestaurantDevice extends Model
{
    use HasFactory;

    protected $table = 'restaurant_devices';

    protected $fillable = [
        'restaurant_id',
        'restaurant_user_id',
        'device_token',
        'device_type'
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class, 'restaurant_id');
    }

    public function restaurantUser()
    {
        return $this->belongsTo(RestaurantUser::class, 'restaurant_user_id');
    }
}
