<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Settlement extends Model
{
    protected $fillable = [
        'rider_id',
        'settlement_code',
        'amount',
        'status',
        'settlement_date',
        'reference_number',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
