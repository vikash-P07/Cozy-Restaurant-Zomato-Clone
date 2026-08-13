<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Carbon;

class DashboardController extends Controller
{
    public function index()
    {
        $today = Carbon::today();
        $deliveredStatuses = ['Delivered', 'delivered', Order::STATUS_DELIVERED];
        $cancelledStatuses = ['Cancelled', 'cancelled', Order::STATUS_CANCELLED, 'Rejected', 'rejected', Order::STATUS_REJECTED];

        // Fetch KPIs for all 11 cards
        $todaysOrders = Order::whereDate('created_at', $today)->count();
        $todaysRevenue = round((float) Order::whereDate('created_at', $today)->whereIn('status', $deliveredStatuses)->sum('amount'), 2);
        $todaysDeliveries = Order::whereDate('created_at', $today)->whereIn('status', $deliveredStatuses)->count();

        $activeRestaurants = Restaurant::whereIn('status', ['Active', 'active', 'Approved', 'approved'])->count();
        $activeRiders = DeliveryPartner::whereIn('status', ['Active', 'active', 'Online', 'online'])->count();
        $activeCustomers = User::where('role', 'customer')->where(function($q) {
            $q->whereIn('status', ['Active', 'active', '1', 1])->orWhereNull('status');
        })->count();

        $pendingApprovals = Restaurant::whereIn('status', ['Pending', 'pending'])->count() + DeliveryPartner::whereIn('status', ['Pending', 'pending'])->count();
        $cancelledOrders = Order::whereIn('status', $cancelledStatuses)->count();
        $completedOrders = Order::whereIn('status', $deliveredStatuses)->count();
        $refundRequests = Order::where(function($q) {
            $q->whereIn('refund_status', ['Pending', 'pending', 'Requested', 'requested'])
              ->orWhereIn('status', ['Refunded', 'refunded', Order::STATUS_REFUNDED]);
        })->count();
        $pendingWithdrawals = \App\Models\WithdrawRequest::whereIn('status', ['Pending', 'pending'])->count();

        // Legacy compatibility variables
        $totalOrders = Order::count();
        $totalRevenue = round((float) Order::whereIn('status', $deliveredStatuses)->sum('amount'), 2);
        $activeUsers = $activeCustomers;
        $totalRestaurants = $activeRestaurants;
        $deliveryPartners = $activeRiders;

        // Fetch recent 10 orders
        $recentOrders = Order::orderBy('created_at', 'desc')->take(10)->get();

        // Group orders by status
        $ordersByStatusRaw = Order::select('status', DB::raw('count(*) as count'))
            ->groupBy('status')
            ->pluck('count', 'status')
            ->toArray();

        $statuses = ['Pending' => 0, 'Preparing' => 0, 'On the way' => 0, 'Delivered' => 0, 'Cancelled' => 0];
        foreach ($ordersByStatusRaw as $status => $count) {
            $normalized = ucwords(strtolower($status));
            if (array_key_exists($normalized, $statuses)) {
                $statuses[$normalized] += $count;
            } else {
                $statuses[$status] = $count;
            }
        }

        // Get weekly analytics (for the last 7 days) via optimized aggregate query
        $sevenDaysAgo = Carbon::now()->subDays(6)->startOfDay();
        $dailyStats = Order::select(
                DB::raw('DATE(created_at) as date_val'),
                DB::raw('count(*) as total_orders'),
                DB::raw('SUM(CASE WHEN status IN ("Delivered","delivered","' . Order::STATUS_DELIVERED . '") THEN amount ELSE 0 END) as total_revenue')
            )
            ->where('created_at', '>=', $sevenDaysAgo)
            ->groupBy('date_val')
            ->pluck('total_revenue', 'date_val')
            ->toArray();

        $dailyOrderCounts = Order::select(
                DB::raw('DATE(created_at) as date_val'),
                DB::raw('count(*) as total_orders')
            )
            ->where('created_at', '>=', $sevenDaysAgo)
            ->groupBy('date_val')
            ->pluck('total_orders', 'date_val')
            ->toArray();

        $weeklyData = [];
        for ($i = 6; $i >= 0; $i--) {
            $date = Carbon::now()->subDays($i);
            $dateStr = $date->toDateString();
            $dayName = $date->format('D');

            $weeklyData[] = [
                'day' => $dayName,
                'orders' => $dailyOrderCounts[$dateStr] ?? 0,
                'revenue' => round((float) ($dailyStats[$dateStr] ?? 0), 2),
            ];
        }

        return view('dashboard', compact(
            'todaysOrders',
            'todaysRevenue',
            'todaysDeliveries',
            'activeRestaurants',
            'activeRiders',
            'activeCustomers',
            'pendingApprovals',
            'cancelledOrders',
            'completedOrders',
            'refundRequests',
            'pendingWithdrawals',
            'totalOrders',
            'totalRevenue',
            'activeUsers',
            'totalRestaurants',
            'deliveryPartners',
            'recentOrders',
            'statuses',
            'weeklyData'
        ));
    }

    public function profile()
    {
        return view('profile');
    }
}
