<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DeliveryPartner extends Model
{
    protected $fillable = [
        'name',
        'avatar',
        'phone',
        'email',
        'vehicle_type',
        'vehicle_number',
        'rc_number',
        'rc_document',
        'insurance_status',
        'kyc_status',
        'status',
        'rating',
        'aadhaar_number',
        'driving_license'
    ];

    public function orders()
    {
        return $this->hasMany(Order::class);
    }
}
