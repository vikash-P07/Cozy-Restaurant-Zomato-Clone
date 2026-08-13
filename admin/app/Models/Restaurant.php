<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Restaurant extends Model
{
    protected $fillable = [
        'name',
        'logo',
        'cuisine_type',
        'city',
        'address',
        'commission_rate',
        'rating',
        'delivery_time',
        'distance',
        'contact_number',
        'description',
        'status',
        'owner_name',
        'owner_phone',
        'owner_email',
        'bank_name',
        'bank_account',
        'bank_ifsc',
        'fssai_license',
        'gst_certificate',
        'pan_card',
        'fssai_status',
        'gst_status',
        'pan_status',
        'bank_status'
    ];

    public function orders()
    {
        return $this->hasMany(Order::class);
    }

    public function documents()
    {
        return $this->hasMany(RestaurantDocument::class);
    }

    public function bankAccount()
    {
        return $this->hasOne(RestaurantBankAccount::class);
    }

    public function images()
    {
        return $this->hasMany(RestaurantImage::class);
    }

    public function settings()
    {
        return $this->hasOne(RestaurantSetting::class);
    }

    public function location()
    {
        return $this->hasOne(RestaurantLocation::class);
    }

    public function users()
    {
        return $this->hasMany(RestaurantUser::class);
    }
}
