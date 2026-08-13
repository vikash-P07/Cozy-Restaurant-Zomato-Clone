<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Bonus extends Model
{
    protected $fillable = [
        'rider_id',
        'amount',
        'type',
        'description',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
