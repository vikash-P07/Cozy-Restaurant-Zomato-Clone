<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Earning extends Model
{
    protected $fillable = [
        'rider_id',
        'order_id',
        'base_delivery_fee',
        'distance_charges',
        'peak_hour_bonus',
        'rain_bonus',
        'festival_bonus',
        'customer_tip',
        'referral_bonus',
        'other_incentives',
        'admin_commission',
        'tax_deduction',
        'amount',
        'status',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }

    public function order()
    {
        return $this->belongsTo(Order::class, 'order_id');
    }
}
