<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Food extends Model
{
    protected $table = 'foods';

    protected $fillable = [
        'restaurant_id',
        'food_category_id',
        'name',
        'description',
        'price',
        'discount_price',
        'preparation_time',
        'gst',
        'packing_charges',
        'ingredients',
        'image',
        'is_veg',
        'is_available'
    ];

    protected $casts = [
        'is_veg' => 'boolean',
        'is_available' => 'boolean',
        'price' => 'float',
        'discount_price' => 'float',
        'gst' => 'float',
        'packing_charges' => 'float',
        'preparation_time' => 'integer'
    ];

    public function category()
    {
        return $this->belongsTo(FoodCategory::class, 'food_category_id');
    }

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function variants()
    {
        return $this->hasMany(FoodVariant::class, 'food_id');
    }

    public function addons()
    {
        return $this->hasMany(FoodAddon::class, 'food_id');
    }

    public function images()
    {
        return $this->hasMany(FoodImage::class, 'food_id');
    }
}
