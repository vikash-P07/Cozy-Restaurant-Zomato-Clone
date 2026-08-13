<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RestaurantLocation extends Model
{
    use HasFactory;

    protected $table = 'restaurant_locations';

    protected $fillable = [
        'restaurant_id',
        'latitude',
        'longitude',
        'address',
        'city',
        'pincode',
        'delivery_radius'
    ];

    protected $casts = [
        'latitude'         => 'float',
        'longitude'        => 'float',
        'delivery_radius'  => 'float',
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class, 'restaurant_id');
    }
}
