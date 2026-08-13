<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Restaurant;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Cache;

class RestaurantDashboardApiController extends Controller
{
    private function getRestaurant(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            abort(response()->json(['success' => false, 'message' => 'Unauthorized'], 401));
        }
        return $restaurant;
    }

    public function dashboard(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;

        // Today's boundaries
        $todayStart = Carbon::today();
        $todayEnd = Carbon::today()->endOfDay();

        // 1. Counts
        $todayOrdersCount = Order::where('restaurant_id', $restaurantId)
            ->whereBetween('created_at', [$todayStart, $todayEnd])
            ->count();

        $pendingOrdersCount = Order::where('restaurant_id', $restaurantId)
            ->whereIn('status', [Order::STATUS_PENDING, Order::STATUS_ACCEPTED])
            ->count();

        $preparingOrdersCount = Order::where('restaurant_id', $restaurantId)
            ->where('status', Order::STATUS_PREPARING)
            ->count();

        $readyOrdersCount = Order::where('restaurant_id', $restaurantId)
            ->where('status', Order::STATUS_READY)
            ->count();

        $todayEarnings = Order::where('restaurant_id', $restaurantId)
            ->whereBetween('created_at', [$todayStart, $todayEnd])
            ->where('status', Order::STATUS_DELIVERED)
            ->sum('amount');

        $completedOrdersCount = Order::where('restaurant_id', $restaurantId)
            ->whereBetween('created_at', [$todayStart, $todayEnd])
            ->where('status', Order::STATUS_DELIVERED)
            ->count();

        $cancelledOrdersCount = Order::where('restaurant_id', $restaurantId)
            ->whereBetween('created_at', [$todayStart, $todayEnd])
            ->whereIn('status', [Order::STATUS_CANCELLED, Order::STATUS_REJECTED, Order::STATUS_REFUNDED])
            ->count();

        // Gross Sales (delivered + preparing + pending) for today
        $grossSales = Order::where('restaurant_id', $restaurantId)
            ->whereBetween('created_at', [$todayStart, $todayEnd])
            ->whereNotIn('status', [Order::STATUS_CANCELLED, Order::STATUS_REJECTED])
            ->sum('amount');

        // 2. Average prep time calculation
        $avgTimeQuery = DB::table('orders')
            ->join('order_status_history as start', function($join) {
                $join->on('orders.id', '=', 'start.order_id')
                     ->whereIn('start.status', ['Pending', 'Restaurant Accepted']);
            })
            ->join('order_status_history as end', function($join) {
                $join->on('orders.id', '=', 'end.order_id')
                     ->where('end.status', 'Ready For Pickup');
            })
            ->where('orders.restaurant_id', $restaurantId)
            ->select(DB::raw('AVG(TIMESTAMPDIFF(MINUTE, start.created_at, end.created_at)) as avg_time'))
            ->first();

        $avgPrepTime = 25; // Default fallback
        if ($avgTimeQuery && $avgTimeQuery->avg_time) {
            $avgPrepTime = (int)round($avgTimeQuery->avg_time);
        }

        return response()->json([
            'success' => true,
            'message' => 'Dashboard stats retrieved successfully',
            'data' => [
                'restaurant_name' => $restaurant->name,
                'restaurant_logo' => $restaurant->logo ? asset($restaurant->logo) : null,
                'status' => $restaurant->status,
                'today_orders' => $todayOrdersCount,
                'pending_orders' => $pendingOrdersCount,
                'preparing_orders' => $preparingOrdersCount,
                'ready_orders' => $readyOrdersCount,
                'today_earnings' => (float)$todayEarnings,
                'avg_preparation_time' => $avgPrepTime . ' mins',
                'completed_orders' => $completedOrdersCount,
                'cancelled_orders' => $cancelledOrdersCount,
                'rating' => (float)$restaurant->rating,
                'gross_sales' => (float)$grossSales
            ]
        ]);
    }

    public function recentOrders(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $recentOrders = Order::where('restaurant_id', $restaurant->id)
            ->orderBy('created_at', 'desc')
            ->take(5)
            ->get()
            ->map(function($o) {
                return [
                    'id' => $o->id,
                    'order_code' => $o->order_code,
                    'customer_name' => $o->customer_name,
                    'amount' => (float)$o->amount,
                    'payment_status' => $o->payment_status ?? 'Paid', // standard fallback
                    'status' => $o->status,
                    'created_at_formatted' => $o->created_at ? $o->created_at->diffForHumans() : 'just now'
                ];
            });

        return response()->json([
            'success' => true,
            'message' => 'Recent orders retrieved successfully',
            'data' => $recentOrders
        ]);
    }

    public function notifications(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        
        // Fetch notifications targeting restaurants
        $notifications = Notification::where(function($query) {
                $query->where('target_audience', 'all_restaurants')
                      ->orWhere('target_audience', 'all');
            })
            ->where('status', 'sent')
            ->orderBy('created_at', 'desc')
            ->get();

        // Get read notifications cache
        $cacheKey = "restaurant_{$restaurant->id}_read_notifications";
        $readIds = Cache::get($cacheKey, []);

        $unreadCount = 0;
        $formatted = $notifications->map(function($n) use ($readIds, &$unreadCount) {
            $isRead = in_array($n->id, $readIds);
            if (!$isRead) {
                $unreadCount++;
            }
            return [
                'id' => $n->id,
                'title' => $n->title,
                'message' => $n->message,
                'image_url' => $n->image_url,
                'is_read' => $isRead,
                'created_at' => $n->created_at ? $n->created_at->toIso8601String() : null
            ];
        });

        return response()->json([
            'success' => true,
            'message' => 'Notifications retrieved successfully',
            'data' => [
                'unread_count' => $unreadCount,
                'notifications' => $formatted
            ]
        ]);
    }

    public function markNotificationRead(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $notificationId = $request->input('notification_id');
        
        $cacheKey = "restaurant_{$restaurant->id}_read_notifications";
        $readIds = Cache::get($cacheKey, []);

        if ($notificationId) {
            if (!in_array($notificationId, $readIds)) {
                $readIds[] = (int)$notificationId;
                Cache::put($cacheKey, $readIds, now()->addDays(30));
            }
        } else {
            // Mark all as read
            $allIds = Notification::where(function($query) {
                    $query->where('target_audience', 'all_restaurants')
                          ->orWhere('target_audience', 'all');
                })
                ->where('status', 'sent')
                ->pluck('id')
                ->toArray();
            
            Cache::put($cacheKey, $allIds, now()->addDays(30));
        }

        return response()->json([
            'success' => true,
            'message' => 'Notifications marked as read'
        ]);
    }

    public function updateStatus(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $request->validate([
            'status' => 'required|string|in:Open,Closed,Active,Busy,Temporarily Closed'
        ]);

        $statusInput = $request->input('status');
        
        // Map Open to Active for customer visibility
        if ($statusInput === 'Open' || $statusInput === 'Active') {
            $restaurant->status = 'Active';
        } else {
            $restaurant->status = $statusInput;
        }

        $restaurant->save();

        // Clear Customer homepage cache so status syncs instantly
        \App\Http\Controllers\Api\V1\CustomerApiController::clearCache();

        return response()->json([
            'success' => true,
            'message' => 'Restaurant status updated successfully',
            'data' => [
                'status' => $restaurant->status
            ]
        ]);
    }

    public function statistics(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;

        $totalOrders = Order::where('restaurant_id', $restaurantId)->count();
        $totalEarnings = Order::where('restaurant_id', $restaurantId)
            ->where('status', Order::STATUS_DELIVERED)
            ->sum('amount');

        $avgOrderValue = $totalOrders > 0 ? ($totalEarnings / $totalOrders) : 0;

        // Weekly revenue and orders trend (past 7 days)
        $trend = [];
        for ($i = 6; $i >= 0; $i--) {
            $date = Carbon::now()->subDays($i);
            $dayOrders = Order::where('restaurant_id', $restaurantId)
                ->whereDate('created_at', $date->toDateString())
                ->count();
            $dayRevenue = Order::where('restaurant_id', $restaurantId)
                ->whereDate('created_at', $date->toDateString())
                ->where('status', Order::STATUS_DELIVERED)
                ->sum('amount');
            
            $trend[] = [
                'day' => $date->format('D'),
                'date' => $date->toDateString(),
                'orders' => $dayOrders,
                'revenue' => (float)$dayRevenue
            ];
        }

        return response()->json([
            'success' => true,
            'message' => 'Statistics retrieved successfully',
            'data' => [
                'total_orders' => $totalOrders,
                'total_earnings' => (float)$totalEarnings,
                'avg_order_value' => (float)round($avgOrderValue, 2),
                'rating' => (float)$restaurant->rating,
                'weekly_stats' => $trend
            ]
        ]);
    }
}
