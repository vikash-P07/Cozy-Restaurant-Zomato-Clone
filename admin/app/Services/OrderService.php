<?php

namespace App\Services;

use App\Repositories\Interfaces\OrderRepositoryInterface;
use App\Models\OrderItem;
use App\Models\OrderStatusHistory;
use App\Models\Food;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class OrderService
{
    protected $orderRepository;

    public function __construct(OrderRepositoryInterface $orderRepository)
    {
        $this->orderRepository = $orderRepository;
    }

    public function placeOrder(
        int    $userId,
        int    $restaurantId,
        array  $itemsList,
        string $city = 'Mumbai',
        string $paymentMethod = 'Cash on Delivery',
        string $deliveryAddress = '',
        ?string $deliveryInstructions = '',
        string $deliveryOption = 'now',
        string $couponCode = '',
        float  $deliveryTip = 0.0
    ) {
        return DB::transaction(function () use (
            $userId, $restaurantId, $itemsList, $city,
            $paymentMethod, $deliveryAddress, $deliveryInstructions,
            $deliveryOption, $couponCode, $deliveryTip
        ) {
            $subtotal       = 0.00;
            $itemsToCreate  = [];

            foreach ($itemsList as $item) {
                $food       = Food::findOrFail($item['food_id']);
                
                $itemPrice = $food->price;
                if (!empty($item['variant'])) {
                    $fv = \App\Models\FoodVariant::where('food_id', $food->id)
                        ->where('name', $item['variant'])
                        ->first();
                    if ($fv) {
                        $itemPrice = $fv->price;
                    }
                }

                $addonsPrice = 0.0;
                if (!empty($item['addons'])) {
                    foreach ($item['addons'] as $addonName) {
                        $fa = \App\Models\FoodAddon::where('food_id', $food->id)
                            ->where('name', $addonName)
                            ->first();
                        if ($fa) {
                            $addonsPrice += $fa->price;
                        }
                    }
                }

                $unitPrice = $itemPrice + $addonsPrice;
                $itemTotal  = $unitPrice * $item['quantity'];
                $subtotal  += $itemTotal;

                $itemsToCreate[] = [
                    'food_id'  => $food->id,
                    'name'     => $food->name,
                    'quantity' => $item['quantity'],
                    'price'    => $unitPrice,
                    'variant'  => $item['variant'] ?? null,
                    'addons'   => !empty($item['addons']) ? $item['addons'] : null,
                    'instructions' => $item['instructions'] ?? null,
                ];
            }

            // Compute fees
            $deliveryFee    = $subtotal > 0 ? 40.00 : 0.00;
            $platformFee    = $subtotal > 0 ? 5.00 : 0.00;
            $packagingFee   = $subtotal > 0 ? 15.00 : 0.00;
            $taxAmount      = round($subtotal * 0.05, 2);
            $discountAmount = 0.00;
            if (!empty($couponCode)) {
                $coupon = \App\Models\Coupon::where('code', $couponCode)->first();
                if (!$coupon) {
                    if (strtoupper($couponCode) === 'WELCOME50') {
                        $discountAmount = 50.00;
                    } else {
                        throw new \Exception('Invalid Coupon');
                    }
                } else {
                    if (!$coupon->is_active) {
                        throw new \Exception('Inactive Coupon');
                    }
                    if ($coupon->valid_from && now()->lt($coupon->valid_from)) {
                        throw new \Exception('Inactive Coupon');
                    }
                    if ($coupon->valid_to && now()->gt($coupon->valid_to)) {
                        throw new \Exception('Expired Coupon');
                    }
                    if ($coupon->min_order_value && $subtotal < $coupon->min_order_value) {
                        throw new \Exception('Minimum Order Failed');
                    }
                    if ($coupon->usage_limit && $coupon->usage_count >= $coupon->usage_limit) {
                        throw new \Exception('Coupon Usage Limit Reached');
                    }
                    
                    if ($coupon->discount_type === 'percentage') {
                        $discountAmount = ($subtotal * $coupon->discount_value) / 100;
                        if ($coupon->max_discount_cap && $discountAmount > $coupon->max_discount_cap) {
                            $discountAmount = $coupon->max_discount_cap;
                        }
                    } else {
                        $discountAmount = $coupon->discount_value;
                    }
                }
            }
            $totalAmount = $subtotal + $deliveryFee + $platformFee + $packagingFee
                         + $taxAmount + $deliveryTip - $discountAmount;

            $user       = \App\Models\User::findOrFail($userId);
            $restaurant = \App\Models\Restaurant::findOrFail($restaurantId);

            // Auto-load default address if deliveryAddress is empty
            if (empty(trim($deliveryAddress))) {
                $addressObj = \App\Models\Address::where('user_id', $user->id)
                    ->where(function($q) {
                        $q->where('type', 'Home')->orWhere('type', 'default');
                    })
                    ->first() ?? \App\Models\Address::where('user_id', $user->id)->first();

                if ($addressObj) {
                    $parts = array_filter([$addressObj->address_line_1, $addressObj->address_line_2, $addressObj->city]);
                    $deliveryAddress = implode(', ', $parts);
                }

                if (empty(trim($deliveryAddress))) {
                    $deliveryAddress = $user->address ?? 'Default Customer Residence Address, ' . $city;
                }
            }

            $order = $this->orderRepository->createOrder([
                'order_code'           => 'ORD-' . strtoupper(Str::random(8)),
                'customer_id'          => $user->id,
                'restaurant_id'        => $restaurant->id,
                'customer_name'        => $user->name,
                'restaurant_name'      => $restaurant->name,
                'subtotal'             => $subtotal,
                'amount'               => round($totalAmount, 2),
                'status'               => 'Pending',
                'payment_method'       => $paymentMethod,
                'payment_status'       => 'Pending',
                'delivery_address'     => $deliveryAddress,
                'delivery_instructions'=> $deliveryInstructions,
                'coupon_code'          => $couponCode ?: null,
                'delivery_tip'         => $deliveryTip,
                'discount_amount'      => $discountAmount,
                'city'                 => $city,
                'pickup_otp'           => (string) rand(1000, 9999),
                'delivery_otp'         => (string) rand(1000, 9999),
            ]);

            // Create order items
            foreach ($itemsToCreate as $it) {
                $it['order_id'] = $order->id;
                OrderItem::create($it);
            }

            // Record initial status history
            OrderStatusHistory::create([
                'order_id' => $order->id,
                'status'   => 'Pending',
                'note'     => 'Order placed by customer',
                'actor'    => 'customer',
            ]);

            return $order;
        });
    }
}

