<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\OrderStatusHistory;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class OrderController extends Controller
{
    /**
     * Helper: format a single order for list view.
     */
    /**
     * Helper: format a single order for list view.
     */
    private function formatOrder(Order $order, bool $withItems = true): array
    {
        $data = [
            'id'                  => $order->id,
            'order_code'          => $order->order_code,
            'status'              => $order->status,
            'amount'              => $order->amount,
            'subtotal'            => $order->subtotal,
            'delivery_tip'        => $order->delivery_tip,
            'discount_amount'     => $order->discount_amount,
            'payment_method'      => $order->payment_method,
            'payment_status'      => $order->payment_status,
            'delivery_address'    => $order->delivery_address,
            'pickup_otp'          => $order->pickup_otp,
            'delivery_otp'        => $order->delivery_otp,
            'eta'                 => $order->eta,
            'is_cancellable'      => $order->isCancellable(),
            'cancellation_reason' => $order->cancellation_reason,
            'refund_status'       => $order->refund_status,
            'refund_amount'       => $order->refund_amount,
            'created_at'          => $order->created_at?->toIso8601String(),
            'restaurant'          => [
                'id'    => $order->restaurant_id,
                'name'  => $order->restaurant_name ?? ($order->restaurant?->name ?? 'Restaurant'),
                'image' => $order->restaurant?->logo ?? null,
            ],
            'customer'            => [
                'id'    => $order->customer_id,
                'name'  => $order->customer_name ?? ($order->customer?->name ?? 'Customer'),
                'phone' => $order->customer?->phone ?? null,
            ],
            'rider'               => ($order->deliveryPartner ?? $order->rider) ? [
                'id'    => ($order->deliveryPartner ?? $order->rider)->id,
                'name'  => ($order->deliveryPartner ?? $order->rider)->name,
                'phone' => ($order->deliveryPartner ?? $order->rider)->phone ?? null,
            ] : null,
            'delivery_partner'    => ($order->deliveryPartner ?? $order->rider) ? [
                'id'    => ($order->deliveryPartner ?? $order->rider)->id,
                'name'  => ($order->deliveryPartner ?? $order->rider)->name,
                'phone' => ($order->deliveryPartner ?? $order->rider)->phone ?? null,
            ] : null,
        ];

        if ($withItems || $order->relationLoaded('items')) {
            $data['items'] = $order->items ? $order->items->map(fn($item) => [
                'id'       => $item->id,
                'food_id'  => $item->food_id,
                'name'     => $item->name,
                'quantity' => $item->quantity,
                'price'    => $item->price,
                'image'    => $item->food?->image ?? null,
                'variant'  => $item->variant,
                'addons'   => $item->addons ?? [],
            ])->toArray() : [];

            if ($order->relationLoaded('statusHistory')) {
                $data['status_history'] = $order->statusHistory->map(fn($h) => [
                    'status'     => $h->status,
                    'note'       => $h->note,
                    'actor'      => $h->actor,
                    'created_at' => $h->created_at?->toIso8601String(),
                ])->toArray();
            }
        }

        return $data;
    }

    /**
     * GET /customer/orders — all orders for authenticated customer
     */
    public function myOrders(Request $request)
    {
        $userId = $request->query('user_id');
        if (!$userId) {
            return response()->json(['status' => 'error', 'message' => 'user_id required'], 422);
        }

        $orders = Order::where('customer_id', $userId)
            ->with(['items.food', 'restaurant', 'customer', 'deliveryPartner'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'status' => 'success',
            'orders' => $orders->map(fn($o) => $this->formatOrder($o, true)),
        ]);
    }

    /**
     * GET /customer/orders/active
     */
    public function activeOrders(Request $request)
    {
        $userId = $request->query('user_id');
        $orders = Order::where('customer_id', $userId)
            ->whereIn('status', Order::ACTIVE_STATUSES)
            ->with(['items.food', 'restaurant', 'customer', 'deliveryPartner'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'status' => 'success',
            'orders' => $orders->map(fn($o) => $this->formatOrder($o, true)),
        ]);
    }

    /**
     * GET /customer/orders/completed
     */
    public function completedOrders(Request $request)
    {
        $userId = $request->query('user_id');
        $orders = Order::where('customer_id', $userId)
            ->whereIn('status', Order::COMPLETED_STATUSES)
            ->with(['items.food', 'restaurant', 'customer', 'deliveryPartner'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'status' => 'success',
            'orders' => $orders->map(fn($o) => $this->formatOrder($o, true)),
        ]);
    }

    /**
     * GET /customer/orders/cancelled
     */
    public function cancelledOrders(Request $request)
    {
        $userId = $request->query('user_id');
        $orders = Order::where('customer_id', $userId)
            ->whereIn('status', Order::CANCELLED_STATUSES)
            ->with(['items.food', 'restaurant', 'customer', 'deliveryPartner'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'status' => 'success',
            'orders' => $orders->map(fn($o) => $this->formatOrder($o, true)),
        ]);
    }

    /**
     * GET /customer/orders/{id} — full order detail
     */
    public function orderDetail(Request $request, $id)
    {
        $userId = $request->query('user_id');
        $order  = Order::where('id', $id)
            ->where('customer_id', $userId)
            ->with(['restaurant', 'items.food', 'statusHistory', 'deliveryPartner', 'customer'])
            ->first();

        if (!$order) {
            return response()->json(['status' => 'error', 'message' => 'Order not found'], 404);
        }

        return response()->json([
            'status' => 'success',
            'order'  => $this->formatOrder($order, withItems: true),
        ]);
    }

    /**
     * POST /customer/orders/{id}/cancel
     */
    public function cancelOrder(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required|integer',
            'reason'  => 'nullable|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 'error', 'errors' => $validator->errors()], 422);
        }

        $order = Order::where('id', $id)
            ->where('customer_id', $request->user_id)
            ->first();

        if (!$order) {
            return response()->json(['status' => 'error', 'message' => 'Order not found'], 404);
        }

        if (!$order->isCancellable()) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Order cannot be cancelled at this stage (only Pending orders can be cancelled)',
            ], 422);
        }

        $order->update([
            'status'              => Order::STATUS_CANCELLED,
            'cancellation_reason' => $request->reason ?? 'Cancelled by customer',
        ]);

        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status'   => Order::STATUS_CANCELLED,
            'note'     => $request->reason ?? 'Cancelled by customer',
            'actor'    => 'customer',
        ]);

        return response()->json([
            'status'  => 'success',
            'message' => 'Order cancelled successfully',
        ]);
    }
}
