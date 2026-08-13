<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Review extends Model
{
    protected $fillable = [
        'restaurant_id',
        'customer_id',
        'order_id',
        'rating',
        'food_rating',
        'delivery_rating',
        'packaging_rating',
        'comment',
        'photos'
    ];

    protected $casts = [
        'rating' => 'float',
        'food_rating' => 'integer',
        'delivery_rating' => 'integer',
        'packaging_rating' => 'integer',
        'photos' => 'array'
    ];

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'customer_id');
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    public function reply(): HasOne
    {
        return $this->hasOne(ReviewReply::class);
    }

    public function report(): HasOne
    {
        return $this->hasOne(ReviewReport::class);
    }

    protected static function booted(): void
    {
        static::saved(function (Review $review) {
            $review->recalculateRestaurantRating();
        });

        static::deleted(function (Review $review) {
            $review->recalculateRestaurantRating();
        });
    }

    public function recalculateRestaurantRating(): void
    {
        if ($this->restaurant_id) {
            $avg = self::where('restaurant_id', $this->restaurant_id)->avg('rating');
            $avgRating = $avg ? round((float)$avg, 1) : 4.0;

            Restaurant::where('id', $this->restaurant_id)->update(['rating' => $avgRating]);
        }
    }
}
