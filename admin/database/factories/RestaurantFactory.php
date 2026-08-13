<?php

namespace Database\Factories;

use App\Models\Restaurant;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

class RestaurantFactory extends Factory
{
    protected $model = Restaurant::class;

    public function definition(): array
    {
        $name = fake()->company() . ' ' . fake()->randomElement(['Kitchen', 'Bistro', 'Eatery', 'Restaurant', 'Diner', 'Café']);
        return [
            'name'             => $name,
            'slug'             => Str::slug($name) . '-' . fake()->unique()->numberBetween(100, 9999),
            'description'      => fake()->paragraph(2),
            'phone'            => '+91' . fake()->numerify('##########'),
            'email'            => fake()->unique()->companyEmail(),
            'address'          => fake()->streetAddress(),
            'city'             => fake()->randomElement(['Mumbai', 'Pune', 'Bangalore', 'Delhi', 'Hyderabad', 'Chennai']),
            'state'            => fake()->randomElement(['Maharashtra', 'Karnataka', 'Telangana', 'Tamil Nadu', 'Delhi']),
            'pincode'          => fake()->numerify('######'),
            'latitude'         => fake()->latitude(8.0, 37.0),
            'longitude'        => fake()->longitude(68.0, 97.0),
            'logo'             => null,
            'cover_image'      => null,
            'is_active'        => true,
            'is_open'          => true,
            'is_featured'      => fake()->boolean(20),
            'avg_rating'       => fake()->randomFloat(1, 3.0, 5.0),
            'total_reviews'    => fake()->numberBetween(0, 500),
            'min_order_amount' => fake()->randomElement([100, 150, 200, 250]),
            'delivery_time'    => fake()->randomElement([20, 25, 30, 35, 40, 45]),
            'created_at'       => fake()->dateTimeBetween('-1 year', 'now'),
            'updated_at'       => now(),
        ];
    }

    public function closed(): static
    {
        return $this->state(fn (array $attributes) => ['is_open' => false]);
    }

    public function featured(): static
    {
        return $this->state(fn (array $attributes) => ['is_featured' => true]);
    }
}
