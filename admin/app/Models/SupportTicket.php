<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SupportTicket extends Model
{
    protected $fillable = [
        'rider_id',
        'subject',
        'description',
        'status',
        'priority',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
