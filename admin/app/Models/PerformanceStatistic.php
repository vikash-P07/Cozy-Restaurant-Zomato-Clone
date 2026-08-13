<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PerformanceStatistic extends Model
{
    protected $table = 'performance_statistics';

    protected $fillable = [
        'rider_id', 'overall_rating', 'acceptance_rate', 'completion_rate',
        'cancellation_rate', 'average_delivery_time', 'today_deliveries',
        'weekly_deliveries', 'monthly_deliveries', 'lifetime_deliveries'
    ];

    public function rider()
    {
        return $this->belongsTo(User::class, 'rider_id');
    }
}
