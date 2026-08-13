<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OrderItem extends Model
{
    protected $fillable = ['order_id', 'food_id', 'name', 'quantity', 'price', 'variant', 'addons', 'instructions'];

    protected $casts = [
        'price' => 'float',
        'quantity' => 'integer',
        'addons' => 'array',
    ];

    public function order()
    {
        return $this->belongsTo(Order::class);
    }

    public function food()
    {
        return $this->belongsTo(Food::class);
    }
}
