<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class BankAccount extends Model
{
    protected $fillable = [
        'rider_id',
        'account_holder_name',
        'bank_name',
        'account_number',
        'ifsc_code',
        'upi_id',
        'status',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
