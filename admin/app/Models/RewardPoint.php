<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RewardPoint extends Model
{
    protected $table = 'reward_points';

    protected $fillable = ['rider_id', 'points', 'level', 'progress'];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
