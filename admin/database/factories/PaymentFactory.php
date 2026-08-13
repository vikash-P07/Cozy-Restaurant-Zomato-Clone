<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

class PaymentFactory extends Factory
{
    public function definition(): array
    {
        $amount    = fake()->randomFloat(2, 50, 5000);
        $gatewayFee = round($amount * 0.02, 2);

        return [
            'payment_number' => 'PAY-' . date('Ymd') . '-' . strtoupper(Str::random(6)),
            'payable_type'   => 'App\\Models\\Order',
            'payable_id'     => 1,
            'payment_type'   => fake()->randomElement(['order_payment', 'refund', 'wallet_topup', 'tip']),
            'payment_method' => fake()->randomElement(['razorpay', 'wallet', 'upi', 'cod', 'card']),
            'gateway'        => 'razorpay',
            'gateway_txn_id' => 'pay_' . Str::random(16),
            'gateway_order_id' => 'order_' . Str::random(16),
            'amount'         => $amount,
            'fee'            => $gatewayFee,
            'net_amount'     => $amount - $gatewayFee,
            'currency'       => 'INR',
            'status'         => fake()->randomElement(['pending', 'completed', 'failed']),
            'processed_at'   => fake()->optional()->dateTimeThisYear(),
            'created_at'     => fake()->dateTimeBetween('-3 months', 'now'),
            'updated_at'     => now(),
        ];
    }

    public function completed(): static
    {
        return $this->state(fn (array $a) => [
            'status'       => 'completed',
            'processed_at' => now(),
        ]);
    }

    public function failed(): static
    {
        return $this->state(fn (array $a) => ['status' => 'failed', 'processed_at' => null]);
    }
}
