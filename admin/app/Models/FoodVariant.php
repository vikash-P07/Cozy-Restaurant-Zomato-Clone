<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FoodVariant extends Model
{
    protected $table = 'food_variants';

    protected $fillable = [
        'food_id',
        'name',
        'price',
        'is_available'
    ];

    protected $casts = [
        'is_available' => 'boolean',
        'price' => 'float'
    ];

    public function food()
    {
        return $this->belongsTo(Food::class);
    }
}
