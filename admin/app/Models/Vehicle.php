<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Vehicle extends Model
{
    protected $fillable = [
        'rider_id',
        'vehicle_type',
        'brand',
        'model',
        'vehicle_number',
        'rc_number',
        'insurance_status',
        'status',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
