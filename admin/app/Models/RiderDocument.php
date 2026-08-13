<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RiderDocument extends Model
{
    protected $fillable = [
        'rider_id',
        'document_type',
        'document_number',
        'document_file',
        'status',
        'expiry_date',
        'rejection_reason',
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
