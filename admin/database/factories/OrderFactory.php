<?php

namespace Database\Factories;

use App\Models\Order;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

class OrderFactory extends Factory
{
    protected $model = Order::class;

    public function definition(): array
    {
        $subtotal      = fake()->randomFloat(2, 100, 1500);
        $deliveryFee   = fake()->randomElement([0, 20, 30, 40, 50]);
        $discount      = fake()->boolean(30) ? fake()->randomFloat(2, 10, 150) : 0;
        $tax           = round($subtotal * 0.05, 2);
        $total         = $subtotal + $deliveryFee - $discount + $tax;

        $statuses      = ['pending', 'confirmed', 'preparing', 'ready_for_pickup', 'out_for_delivery', 'delivered', 'cancelled'];
        $status        = fake()->randomElement($statuses);

        return [
            'order_number'       => 'ORD-' . strtoupper(Str::random(8)),
            'status'             => $status,
            'subtotal'           => $subtotal,
            'delivery_fee'       => $deliveryFee,
            'discount_amount'    => $discount,
            'tax_amount'         => $tax,
            'total_amount'       => max(0, $total),
            'payment_method'     => fake()->randomElement(['cod', 'razorpay', 'wallet', 'upi']),
            'payment_status'     => $status === 'delivered' ? 'paid' : fake()->randomElement(['pending', 'paid', 'failed']),
            'delivery_address'   => fake()->address(),
            'delivery_latitude'  => fake()->latitude(8.0, 37.0),
            'delivery_longitude' => fake()->longitude(68.0, 97.0),
            'special_instructions' => fake()->optional()->sentence(5),
            'estimated_delivery_time' => fake()->numberBetween(20, 60),
            'created_at'         => fake()->dateTimeBetween('-3 months', 'now'),
            'updated_at'         => now(),
        ];
    }

    public function delivered(): static
    {
        return $this->state(fn (array $a) => [
            'status'         => 'delivered',
            'payment_status' => 'paid',
        ]);
    }

    public function pending(): static
    {
        return $this->state(fn (array $a) => [
            'status'         => 'pending',
            'payment_status' => 'pending',
        ]);
    }

    public function cancelled(): static
    {
        return $this->state(fn (array $a) => [
            'status'         => 'cancelled',
            'payment_status' => 'refunded',
        ]);
    }
}
