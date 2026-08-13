<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RestaurantBankAccount extends Model
{
    use HasFactory;

    protected $table = 'restaurant_bank_accounts';

    protected $fillable = [
        'restaurant_id',
        'account_name',
        'account_number',
        'ifsc_code',
        'bank_name',
        'upi_id',
        'status'
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class, 'restaurant_id');
    }
}
