<?php

namespace App\Repositories\Eloquent;

use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Order;
use App\Models\WithdrawRequest;
use App\Repositories\Interfaces\DashboardRepositoryInterface;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class DashboardRepository implements DashboardRepositoryInterface
{
    public function getKpiStats()
    {
        $today = Carbon::today();
        $deliveredStatuses = ['Delivered', 'delivered', Order::STATUS_DELIVERED];
        $cancelledStatuses = ['Cancelled', 'cancelled', Order::STATUS_CANCELLED, 'Rejected', 'rejected', Order::STATUS_REJECTED];
        $activeRestStatuses = ['Active', 'active', 'Approved', 'approved'];
        $activeRiderStatuses = ['Active', 'active', 'Online', 'online'];
        $pendingStatuses = ['Pending', 'pending'];

        $todaysOrders = Order::whereDate('created_at', $today)->count();
        $todaysRevenue = (float) Order::whereDate('created_at', $today)->whereIn('status', $deliveredStatuses)->sum('amount');
        $todaysDeliveries = Order::whereDate('created_at', $today)->whereIn('status', $deliveredStatuses)->count();

        $activeRestaurants = Restaurant::whereIn('status', $activeRestStatuses)->count();
        $activeRiders = DeliveryPartner::whereIn('status', $activeRiderStatuses)->count();
        $activeCustomers = User::where('role', 'customer')->where(function($q) {
            $q->whereIn('status', ['Active', 'active', '1', 1])->orWhereNull('status');
        })->count();

        $pendingApprovals = Restaurant::whereIn('status', $pendingStatuses)->count() + DeliveryPartner::whereIn('status', $pendingStatuses)->count();
        $cancelledOrders = Order::whereIn('status', $cancelledStatuses)->count();
        $completedOrders = Order::whereIn('status', $deliveredStatuses)->count();
        $refundRequests = Order::where(function($q) {
            $q->whereIn('refund_status', ['Pending', 'pending', 'Requested', 'requested'])
              ->orWhereIn('status', ['Refunded', 'refunded', Order::STATUS_REFUNDED]);
        })->count();
        $pendingWithdrawals = WithdrawRequest::whereIn('status', $pendingStatuses)->count();

        return [
            'todays_orders' => $todaysOrders,
            'todays_revenue' => round($todaysRevenue, 2),
            'todays_deliveries' => $todaysDeliveries,
            'active_restaurants' => $activeRestaurants,
            'active_riders' => $activeRiders,
            'active_customers' => $activeCustomers,
            'pending_approvals' => $pendingApprovals,
            'cancelled_orders' => $cancelledOrders,
            'completed_orders' => $completedOrders,
            'refund_requests' => $refundRequests,
            'pending_withdrawals' => $pendingWithdrawals,
            // Legacy / backward-compatible fields
            'orders' => ['total' => Order::count(), 'change' => 0.0],
            'revenue' => ['total' => round((float)Order::whereIn('status', $deliveredStatuses)->sum('amount'), 2), 'change' => 0.0],
            'users' => ['total' => $activeCustomers, 'change' => 0.0],
            'restaurants' => ['total' => $activeRestaurants, 'change' => 0.0],
            'partners' => ['total' => $activeRiders, 'change' => 0.0],
        ];
    }

    public function getRevenueChartStats(string $period)
    {
        $daysCount = $period === 'weekly' ? 7 : 30;
        $trendData = [];

        for ($i = $daysCount - 1; $i >= 0; $i--) {
            $date = Carbon::now()->subDays($i);
            $dayLabel = $period === 'weekly' ? $date->format('D') : $date->format('M d');
            
            $dayOrders = Order::whereDate('created_at', $date->toDateString())->count();
            $dayRevenue = Order::whereDate('created_at', $date->toDateString())->where('status', 'Delivered')->sum('amount');
            
            $trendData[] = [
                'date' => $dayLabel,
                'orders' => $dayOrders,
                'revenue' => round($dayRevenue, 2),
            ];
        }

        return $trendData;
    }

    public function getOrderStatusStats()
    {
        $statuses = [
            'Pending' => 0,
            'Accepted' => 0,
            'Preparing' => 0,
            'Ready' => 0,
            'Picked Up' => 0,
            'On The Way' => 0,
            'Delivered' => 0,
            'Cancelled' => 0,
            'Refunded' => 0
        ];

        $dbStatuses = Order::select('status', DB::raw('count(*) as count'))
            ->groupBy('status')
            ->get()
            ->pluck('count', 'status')
            ->toArray();

        foreach ($dbStatuses as $status => $count) {
            $normalizedStatus = ucwords(strtolower($status));
            if (array_key_exists($normalizedStatus, $statuses)) {
                $statuses[$normalizedStatus] = $count;
            }
        }

        return $statuses;
    }

    public function getRecentOrders(int $limit)
    {
        return Order::orderBy('created_at', 'desc')->take($limit)->get()->map(function ($o) {
            return [
                'order_id' => $o->id,
                'order_code' => $o->order_code,
                'customer_name' => $o->customer_name,
                'restaurant_name' => $o->restaurant_name,
                'delivery_partner_name' => $o->delivery_partner_name ?: 'Assigning...',
                'amount' => (float)$o->amount,
                'payment_method' => 'Online',
                'status' => $o->status,
                'time' => $o->created_at ? $o->created_at->diffForHumans() : 'just now'
            ];
        })->toArray();
    }

    private function calculateKpi($query, $oneWeekAgo, $twoWeeksAgo, $dateColumn = 'created_at', $sumColumn = null)
    {
        $q1 = clone $query;
        $q2 = clone $query;

        if ($sumColumn) {
            $currentValue = $q1->where($dateColumn, '>=', $oneWeekAgo)->sum($sumColumn);
            $previousValue = $q2->whereBetween($dateColumn, [$twoWeeksAgo, $oneWeekAgo])->sum($sumColumn);
            $total = $query->sum($sumColumn);
        } else {
            $currentValue = $q1->where($dateColumn, '>=', $oneWeekAgo)->count();
            $previousValue = $q2->whereBetween($dateColumn, [$twoWeeksAgo, $oneWeekAgo])->count();
            $total = $query->count();
        }

        $change = 0.00;
        if ($previousValue > 0) {
            $change = (($currentValue - $previousValue) / $previousValue) * 100;
        } elseif ($currentValue > 0) {
            $change = 100.00;
        }

        return [
            'total' => round($total, 2),
            'change' => round($change, 1)
        ];
    }
}
