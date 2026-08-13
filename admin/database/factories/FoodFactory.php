<?php

namespace Database\Factories;

use App\Models\Food;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

class FoodFactory extends Factory
{
    protected $model = Food::class;

    public function definition(): array
    {
        $foodNames = [
            'Chicken Biryani', 'Veg Biryani', 'Mutton Biryani', 'Paneer Butter Masala',
            'Dal Makhani', 'Chole Bhature', 'Aloo Paratha', 'Masala Dosa',
            'Idli Sambar', 'Vada Pav', 'Pav Bhaji', 'Rajma Rice',
            'Butter Chicken', 'Fish Curry', 'Prawn Masala', 'Egg Curry',
            'Veg Fried Rice', 'Chicken Fried Rice', 'Hakka Noodles', 'Manchurian',
            'Burger', 'Cheese Pizza', 'Pepperoni Pizza', 'French Fries',
            'Momos', 'Spring Rolls', 'Samosa', 'Pani Puri',
            'Gulab Jamun', 'Rasgulla', 'Ice Cream', 'Kheer',
        ];

        $name = fake()->randomElement($foodNames);

        return [
            'name'             => $name,
            'slug'             => Str::slug($name) . '-' . fake()->unique()->numberBetween(1000, 9999),
            'description'      => fake()->sentence(10),
            'price'            => fake()->randomFloat(2, 80, 800),
            'discount_price'   => fake()->boolean(30) ? fake()->randomFloat(2, 60, 700) : null,
            'is_veg'           => fake()->boolean(50),
            'is_available'     => true,
            'is_featured'      => fake()->boolean(15),
            'avg_rating'       => fake()->randomFloat(1, 3.0, 5.0),
            'total_reviews'    => fake()->numberBetween(0, 200),
            'preparation_time' => fake()->randomElement([10, 15, 20, 25, 30]),
            'calories'         => fake()->optional()->numberBetween(150, 900),
            'created_at'       => fake()->dateTimeBetween('-6 months', 'now'),
            'updated_at'       => now(),
        ];
    }

    public function unavailable(): static
    {
        return $this->state(fn (array $a) => ['is_available' => false]);
    }

    public function veg(): static
    {
        return $this->state(fn (array $a) => ['is_veg' => true]);
    }

    public function nonVeg(): static
    {
        return $this->state(fn (array $a) => ['is_veg' => false]);
    }
}
