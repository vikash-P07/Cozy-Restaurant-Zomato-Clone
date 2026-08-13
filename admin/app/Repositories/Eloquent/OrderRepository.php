<?php

namespace App\Repositories\Eloquent;

use App\Models\Order;
use App\Repositories\Interfaces\OrderRepositoryInterface;

class OrderRepository implements OrderRepositoryInterface
{
    public function findById(int $id)
    {
        return Order::with(['customer', 'restaurant', 'deliveryPartner'])->findOrFail($id);
    }

    public function getActiveOrdersForUser(int $userId)
    {
        return Order::where('customer_id', $userId)
            ->whereIn('status', ['Preparing', 'Picked up', 'On the way'])
            ->get();
    }

    public function createOrder(array $data)
    {
        return Order::create($data);
    }

    public function updateStatus(int $orderId, string $status)
    {
        $order = Order::findOrFail($orderId);
        $order->update(['status' => $status]);
        return $order;
    }
}
