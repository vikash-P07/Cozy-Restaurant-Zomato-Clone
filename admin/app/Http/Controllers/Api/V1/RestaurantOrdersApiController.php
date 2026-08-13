<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\OrderStatusHistory;
use App\Models\DeliveryPartner;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class RestaurantOrdersApiController extends Controller
{
    private function getRestaurant(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            abort(response()->json(['success' => false, 'message' => 'Unauthorized'], 401));
        }
        return $restaurant;
    }

    /**
     * GET /api/restaurant/orders
     */
    public function index(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        
        $query = Order::where('restaurant_id', $restaurant->id)
            ->with(['customer', 'deliveryPartner']);

        // 1. Status Filter
        $statusFilter = $request->query('status', 'all');
        if ($statusFilter && $statusFilter !== 'all') {
            $mappedStatuses = $this->mapStatusFilter($statusFilter);
            $query->whereIn('status', $mappedStatuses);
        }

        // 2. Search
        $search = $request->query('search');
        if ($search) {
            $query->where(function($q) use ($search) {
                $q->where('order_code', 'like', "%{$search}%")
                  ->orWhere('customer_name', 'like', "%{$search}%")
                  ->orWhereHas('customer', function($subQ) use ($search) {
                      $subQ->where('phone', 'like', "%{$search}%");
                  });
            });
        }

        // 3. Pagination
        $limit = (int)$request->query('limit', 10);
        $orders = $query->orderBy('created_at', 'desc')->paginate($limit);

        $formattedOrders = collect($orders->items())->map(function($o) {
            return $this->formatOrderListItem($o);
        });

        return response()->json([
            'success' => true,
            'message' => 'Orders retrieved successfully',
            'data' => $formattedOrders,
            'meta' => [
                'current_page' => $orders->currentPage(),
                'last_page' => $orders->lastPage(),
                'per_page' => $orders->perPage(),
                'total' => $orders->total(),
                'has_more' => $orders->hasMorePages()
            ]
        ]);
    }

    /**
     * GET /api/restaurant/orders/counts
     */
    public function counts(Request $request)
    {
        $restaurant = $this->getRestaurant($request);

        // Get status counts grouped
        $countsQuery = Order::where('restaurant_id', $restaurant->id)
            ->select('status', DB::raw('count(*) as count'))
            ->groupBy('status')
            ->get();

        $counts = [
            'all' => 0,
            'new' => 0,
            'accepted' => 0,
            'preparing' => 0,
            'ready' => 0,
            'picked_up' => 0,
            'completed' => 0,
            'cancelled' => 0,
        ];

        foreach ($countsQuery as $c) {
            $status = $c->status;
            $count = (int)$c->count;

            $counts['all'] += $count;

            if ($status === Order::STATUS_PENDING) {
                $counts['new'] += $count;
            } elseif ($status === Order::STATUS_ACCEPTED) {
                $counts['accepted'] += $count;
            } elseif ($status === Order::STATUS_PREPARING) {
                $counts['preparing'] += $count;
            } elseif ($status === Order::STATUS_READY) {
                $counts['ready'] += $count;
            } elseif (in_array($status, [Order::STATUS_ASSIGNED, Order::STATUS_PICKED_UP, Order::STATUS_ON_THE_WAY])) {
                $counts['picked_up'] += $count;
            } elseif ($status === Order::STATUS_DELIVERED) {
                $counts['completed'] += $count;
            } elseif (in_array($status, [Order::STATUS_CANCELLED, Order::STATUS_REJECTED, Order::STATUS_REFUNDED])) {
                $counts['cancelled'] += $count;
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Order counts retrieved successfully',
            'data' => $counts
        ]);
    }

    /**
     * GET /api/restaurant/orders/{id}
     */
    public function show(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);

        $order = Order::where('restaurant_id', $restaurant->id)
            ->with(['customer', 'deliveryPartner', 'items.food', 'statusHistory'])
            ->find($id);

        if (!$order) {
            return response()->json(['success' => false, 'message' => 'Order not found'], 404);
        }

        // Subtotal, platform, packaging, delivery fees, taxes, coupon discount, grand total
        $subtotal = (float)$order->subtotal;
        $deliveryFee = $subtotal > 0 ? 40.00 : 0.00;
        $platformFee = $subtotal > 0 ? 5.00 : 0.00;
        $packagingFee = $subtotal > 0 ? 15.00 : 0.00;
        $taxAmount = round($subtotal * 0.05, 2);
        $deliveryTip = (float)$order->delivery_tip;
        $discountAmount = (float)$order->discount_amount;
        $totalAmount = (float)$order->amount;

        $formatted = [
            'id' => $order->id,
            'order_code' => $order->order_code,
            'status' => $order->status,
            'eta' => $order->eta,
            'special_instructions' => $order->delivery_instructions,
            'created_at' => $order->created_at ? $order->created_at->toIso8601String() : null,
            'created_at_formatted' => $order->created_at ? $order->created_at->diffForHumans() : 'just now',
            'pickup_otp' => $order->pickup_otp,
            'delivery_otp' => $order->delivery_otp,
            
            // Customer Info
            'customer' => [
                'name' => $order->customer_name,
                'phone' => $order->customer?->phone ?? '+91 99999 88888',
                'email' => $order->customer?->email ?? null,
            ],

            // Delivery Address & Location
            'delivery_address' => $order->delivery_address ?? 'No address provided',
            'latitude' => (float)($order->latitude ?? 19.0760), // Mumbai fallback coords
            'longitude' => (float)($order->longitude ?? 72.8777),

            // Financials
            'payment_method' => $order->payment_method ?? 'Cash on Delivery',
            'payment_status' => $order->payment_status ?? 'Pending',
            'financials' => [
                'subtotal' => $subtotal,
                'delivery_fee' => $deliveryFee,
                'platform_fee' => $platformFee,
                'packaging_fee' => $packagingFee,
                'tax' => $taxAmount,
                'delivery_tip' => $deliveryTip,
                'discount' => $discountAmount,
                'total' => $totalAmount,
            ],

            // Items
            'items' => $order->items->map(function($item) {
                return [
                    'id' => $item->id,
                    'food_id' => $item->food_id,
                    'name' => $item->name,
                    'quantity' => (int)$item->quantity,
                    'price' => (float)$item->price,
                    'image' => $item->food?->image ?? null,
                    'is_veg' => (bool)($item->food?->is_veg ?? true),
                    // Hardcoded standard variant/addons for visual parity with design
                    'variant' => $item->name === 'Classic Signature Dish' ? 'Large, Thin Crust' : null,
                    'addons' => []
                ];
            }),

            // Timeline status history
            'timeline' => $order->statusHistory->map(function($h) {
                return [
                    'status' => $h->status,
                    'note' => $h->note,
                    'actor' => $h->actor,
                    'created_at' => $h->created_at ? $h->created_at->toIso8601String() : null,
                    'time_formatted' => $h->created_at ? $h->created_at->format('h:i A') : ''
                ];
            }),

            // Delivery partner details
            'rider' => $order->deliveryPartner ? [
                'id' => $order->deliveryPartner->id,
                'name' => $order->deliveryPartner->name,
                'phone' => $order->deliveryPartner->phone ?? '+91 99111 22222',
                'vehicle_number' => $order->deliveryPartner->vehicle_number ?? 'N/A',
                'vehicle_type' => $order->deliveryPartner->vehicle_type ?? 'bike',
                'rating' => (float)($order->deliveryPartner->rating ?? 4.5),
            ] : null,
        ];

        return response()->json([
            'success' => true,
            'message' => 'Order details retrieved successfully',
            'data' => $formatted
        ]);
    }

    /**
     * POST /api/restaurant/orders/{id}/accept
     */
    public function accept(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $order = Order::where('restaurant_id', $restaurant->id)->find($id);

        if (!$order) {
            return response()->json(['success' => false, 'message' => 'Order not found'], 404);
        }

        if ($order->status !== Order::STATUS_PENDING) {
            return response()->json(['success' => false, 'message' => 'Order is not in Pending status'], 400);
        }

        $order->status = Order::STATUS_ACCEPTED;
        $order->save();

        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => Order::STATUS_ACCEPTED,
            'note' => 'Order accepted by restaurant',
            'actor' => 'restaurant'
        ]);

        $this->notifyWebsockets($order);

        return response()->json([
            'success' => true,
            'message' => 'Order accepted successfully',
            'data' => $this->formatOrderListItem($order)
        ]);
    }

    /**
     * POST /api/restaurant/orders/{id}/reject
     */
    public function reject(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $order = Order::where('restaurant_id', $restaurant->id)->find($id);

        if (!$order) {
            return response()->json(['success' => false, 'message' => 'Order not found'], 404);
        }

        if ($order->status !== Order::STATUS_PENDING) {
            return response()->json(['success' => false, 'message' => 'Order is not in Pending status'], 400);
        }

        $request->validate([
            'reason' => 'required|string|max:255'
        ]);

        $reason = $request->input('reason');

        $order->status = Order::STATUS_REJECTED;
        $order->cancellation_reason = $reason;
        $order->save();

        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => Order::STATUS_REJECTED,
            'note' => 'Order rejected by restaurant: ' . $reason,
            'actor' => 'restaurant'
        ]);

        $this->notifyWebsockets($order);

        return response()->json([
            'success' => true,
            'message' => 'Order rejected successfully',
            'data' => $this->formatOrderListItem($order)
        ]);
    }

    /**
     * POST /api/restaurant/orders/{id}/preparing
     */
    public function preparing(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $order = Order::where('restaurant_id', $restaurant->id)->find($id);

        if (!$order) {
            return response()->json(['success' => false, 'message' => 'Order not found'], 404);
        }

        if ($order->status !== Order::STATUS_ACCEPTED && $order->status !== Order::STATUS_PENDING) {
            return response()->json(['success' => false, 'message' => 'Order is not in Accepted status'], 400);
        }

        $prepTime = (int)$request->input('preparation_time', 20);

        $order->status = Order::STATUS_PREPARING;
        $order->eta = $prepTime . ' mins';
        $order->save();

        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => Order::STATUS_PREPARING,
            'note' => "Restaurant started preparing. Estimated time: {$prepTime} mins",
            'actor' => 'restaurant'
        ]);

        $this->notifyWebsockets($order);

        return response()->json([
            'success' => true,
            'message' => 'Preparation started successfully',
            'data' => $this->formatOrderListItem($order)
        ]);
    }

    /**
     * POST /api/restaurant/orders/{id}/ready
     */
    public function ready(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $order = Order::where('restaurant_id', $restaurant->id)->find($id);

        if (!$order) {
            return response()->json(['success' => false, 'message' => 'Order not found'], 404);
        }

        if ($order->status !== Order::STATUS_PREPARING) {
            return response()->json(['success' => false, 'message' => 'Order is not in Preparing status'], 400);
        }

        $order->status = Order::STATUS_READY; // Ready For Pickup
        $order->save();

        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => Order::STATUS_READY,
            'note' => 'Food prepared and ready for pickup',
            'actor' => 'restaurant'
        ]);

        $this->notifyWebsockets($order);

        return response()->json([
            'success' => true,
            'message' => 'Order marked as ready for pickup',
            'data' => $this->formatOrderListItem($order)
        ]);
    }

    /**
     * GET /api/restaurant/orders/stream
     * Server-Sent Events stream endpoint for real-time pushing & delivery partner lifecycle simulation
     */
    public function stream(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;

        // Set SSE Headers
        return response()->stream(function() use ($restaurantId) {
            $lastChecked = Carbon::now()->subSeconds(2);
            $activeOrdersTracking = []; // Tracking status transitions for simulation
            $pingCounter = 0;

            while (true) {
                // Check if connection is severed
                if (connection_aborted()) {
                    break;
                }

                // 1. Check for any newly created or updated orders
                $updates = Order::where('restaurant_id', $restaurantId)
                    ->where('updated_at', '>', $lastChecked)
                    ->with(['customer', 'deliveryPartner'])
                    ->get();

                if ($updates->isNotEmpty()) {
                    foreach ($updates as $o) {
                        $this->sendSSEMessage('order_updated', $this->formatOrderListItem($o));
                    }
                    $lastChecked = Carbon::now();
                }

                // 2. Rider Lifecycle Simulation logic
                // Find any orders in "Ready For Pickup" that belong to this restaurant
                $readyOrders = Order::where('restaurant_id', $restaurantId)
                    ->where('status', Order::STATUS_READY)
                    ->get();

                foreach ($readyOrders as $ro) {
                    $orderId = $ro->id;
                    if (!isset($activeOrdersTracking[$orderId])) {
                        // Phase 1: Assign driver after 4-5 seconds
                        $activeOrdersTracking[$orderId] = [
                            'phase' => 'assigning',
                            'next_transition_at' => Carbon::now()->addSeconds(5)
                        ];
                        Log::info("SSE Sim: Order {$orderId} transitioned to ready. Driver dispatch scheduled.");
                    }
                }

                // Process active simulation state transitions
                foreach ($activeOrdersTracking as $id => $track) {
                    if (Carbon::now()->greaterThanOrEqualTo($track['next_transition_at'])) {
                        $order = Order::find($id);
                        if (!$order) {
                            unset($activeOrdersTracking[$id]);
                            continue;
                        }

                        if ($track['phase'] === 'assigning') {
                            // Assign rider
                            $rider = DeliveryPartner::where('status', 'Active')
                                ->where('kyc_status', 'Approved')
                                ->inRandomOrder()
                                ->first();

                            if ($rider) {
                                $order->delivery_partner_id = $rider->id;
                                $order->delivery_partner_name = $rider->name;
                                $order->status = Order::STATUS_ASSIGNED; // Assigned To Driver
                                $order->save();

                                OrderStatusHistory::create([
                                    'order_id' => $order->id,
                                    'status' => Order::STATUS_ASSIGNED,
                                    'note' => "Delivery partner {$rider->name} assigned to order.",
                                    'actor' => 'system'
                                ]);

                                $this->sendSSEMessage('order_updated', $this->formatOrderListItem($order));

                                $activeOrdersTracking[$id] = [
                                    'phase' => 'picked_up',
                                    'next_transition_at' => Carbon::now()->addSeconds(6)
                                ];
                                Log::info("SSE Sim: Driver assigned to Order {$id}. Pick up scheduled.");
                            } else {
                                // Try again next loop if no drivers are active
                                $activeOrdersTracking[$id]['next_transition_at'] = Carbon::now()->addSeconds(5);
                            }
                        } elseif ($track['phase'] === 'picked_up') {
                            // Mark as Picked Up
                            $order->status = Order::STATUS_PICKED_UP;
                            $order->save();

                            OrderStatusHistory::create([
                                'order_id' => $order->id,
                                'status' => Order::STATUS_PICKED_UP,
                                'note' => 'Food picked up by rider. On the way.',
                                'actor' => 'driver'
                            ]);

                            $this->sendSSEMessage('order_updated', $this->formatOrderListItem($order));

                            $activeOrdersTracking[$id] = [
                                'phase' => 'completed',
                                'next_transition_at' => Carbon::now()->addSeconds(6)
                            ];
                            Log::info("SSE Sim: Order {$id} picked up by rider. Delivery scheduled.");
                        } elseif ($track['phase'] === 'completed') {
                            // Mark as Delivered
                            $order->status = Order::STATUS_DELIVERED;
                            $order->payment_status = 'Paid';
                            $order->save();

                            OrderStatusHistory::create([
                                'order_id' => $order->id,
                                'status' => Order::STATUS_DELIVERED,
                                'note' => 'Order delivered successfully.',
                                'actor' => 'driver'
                            ]);

                            $this->sendSSEMessage('order_updated', $this->formatOrderListItem($order));

                            unset($activeOrdersTracking[$id]);
                            Log::info("SSE Sim: Order {$id} marked completed. Simulation ended.");
                        }
                    }
                }

                // Sleep to throttle database hits
                sleep(2);

                $pingCounter++;
                if ($pingCounter >= 5) {
                    $this->sendSSEMessage('ping', ['time' => Carbon::now()->toIso8601String()]);
                    $pingCounter = 0;
                }
            }
        }, [
            'Content-Type' => 'text/event-stream',
            'Cache-Control' => 'no-cache',
            'Connection' => 'keep-alive',
            'X-Accel-Buffering' => 'no', // Disable buffering for Nginx
        ]);
    }

    private function sendSSEMessage(string $event, array $data)
    {
        echo "event: {$event}\n";
        echo "data: " . json_encode($data) . "\n\n";
        ob_flush();
        flush();
    }

    private function mapStatusFilter(string $filter): array
    {
        switch ($filter) {
            case 'new':
                return [Order::STATUS_PENDING];
            case 'accepted':
                return [Order::STATUS_ACCEPTED];
            case 'preparing':
                return [Order::STATUS_PREPARING];
            case 'ready':
                return [Order::STATUS_READY];
            case 'picked_up':
                return [Order::STATUS_ASSIGNED, Order::STATUS_PICKED_UP, Order::STATUS_ON_THE_WAY];
            case 'completed':
                return [Order::STATUS_DELIVERED];
            case 'cancelled':
                return [Order::STATUS_CANCELLED, Order::STATUS_REJECTED, Order::STATUS_REFUNDED];
            default:
                return [];
        }
    }

    private function formatOrderListItem(Order $order): array
    {
        return [
            'id' => $order->id,
            'order_code' => $order->order_code,
            'customer_name' => $order->customer_name,
            'amount' => (float)$order->amount,
            'payment_method' => $order->payment_method ?? 'Cash on Delivery',
            'payment_status' => $order->payment_status ?? 'Pending',
            'status' => $order->status,
            'eta' => $order->eta,
            'created_at_formatted' => $order->created_at ? $order->created_at->diffForHumans() : 'just now',
            'distance_km' => 2.5 // Hardcoded/simulated for design alignment
        ];
    }

    private function notifyWebsockets(Order $order)
    {
        // Mock socket notify for logger
        Log::info("Websocket Broadcast: Order status changed for #{$order->order_code} to '{$order->status}'.");
    }
}
