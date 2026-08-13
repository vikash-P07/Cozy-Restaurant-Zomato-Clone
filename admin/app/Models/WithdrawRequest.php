<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class WithdrawRequest extends Model
{
    protected $fillable = [
        'rider_id',
        'amount',
        'status',
        'bank_name',
        'account_number',
        'ifsc_code',
        'rejection_reason',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
