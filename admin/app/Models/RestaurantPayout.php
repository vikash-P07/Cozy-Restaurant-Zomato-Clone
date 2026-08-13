<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RestaurantPayout extends Model
{
    use HasFactory;

    protected $table = 'restaurant_payouts';

    protected $fillable = [
        'restaurant_id',
        'amount',
        'status',
        'payout_date',
        'reference_number',
        'bank_account_number'
    ];

    protected $casts = [
        'payout_date' => 'datetime',
        'amount' => 'decimal:2'
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class);
    }
}
