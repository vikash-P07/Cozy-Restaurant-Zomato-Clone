<?php

namespace Database\Factories;

use App\Models\DeliveryPartner;
use Illuminate\Database\Eloquent\Factories\Factory;

class DeliveryPartnerFactory extends Factory
{
    protected $model = DeliveryPartner::class;

    public function definition(): array
    {
        return [
            'name'                => fake()->name(),
            'email'               => fake()->unique()->safeEmail(),
            'phone'               => '+91' . fake()->numerify('##########'),
            'profile_photo'       => null,
            'vehicle_type'        => fake()->randomElement(['bicycle', 'motorcycle', 'scooter', 'car']),
            'vehicle_number'      => strtoupper(fake()->bothify('??##??####')),
            'current_latitude'    => fake()->latitude(8.0, 37.0),
            'current_longitude'   => fake()->longitude(68.0, 97.0),
            'is_online'           => fake()->boolean(60),
            'is_active'           => true,
            'is_verified'         => true,
            'avg_rating'          => fake()->randomFloat(1, 3.5, 5.0),
            'total_deliveries'    => fake()->numberBetween(0, 2000),
            'total_earnings'      => fake()->randomFloat(2, 0, 150000),
            'created_at'          => fake()->dateTimeBetween('-1 year', 'now'),
            'updated_at'          => now(),
        ];
    }

    public function online(): static
    {
        return $this->state(fn (array $a) => ['is_online' => true]);
    }

    public function offline(): static
    {
        return $this->state(fn (array $a) => ['is_online' => false]);
    }

    public function unverified(): static
    {
        return $this->state(fn (array $a) => ['is_verified' => false]);
    }
}
