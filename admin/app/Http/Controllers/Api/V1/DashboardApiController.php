<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class DashboardApiController extends Controller
{
    public function stats(Request $request)
    {
        $period = $request->get('period', 'monthly'); // weekly or monthly

        // 1. KPI Counts and Percentage Changes vs Last Week
        $now = Carbon::now();
        $oneWeekAgo = $now->copy()->subDays(7);
        $twoWeeksAgo = $now->copy()->subDays(14);

        $kpis = [
            'orders' => $this->calculateKpi(Order::query(), $oneWeekAgo, $twoWeeksAgo, 'created_at'),
            'revenue' => $this->calculateKpi(Order::where('status', 'Delivered'), $oneWeekAgo, $twoWeeksAgo, 'created_at', 'amount'),
            'users' => $this->calculateKpi(User::where('role', 'customer'), $oneWeekAgo, $twoWeeksAgo, 'created_at'),
            'restaurants' => $this->calculateKpi(Restaurant::query(), $oneWeekAgo, $twoWeeksAgo, 'created_at'),
            'partners' => $this->calculateKpi(DeliveryPartner::query(), $oneWeekAgo, $twoWeeksAgo, 'created_at'),
        ];

        // 2. Line Chart data (Orders & Revenue trend)
        $daysCount = $period === 'weekly' ? 7 : 30;
        $trendData = [];

        for ($i = $daysCount - 1; $i >= 0; $i--) {
            $date = Carbon::now()->subDays($i);
            $dayLabel = $period === 'weekly' ? $date->format('D') : $date->format('M d');
            
            $dayOrders = Order::whereDate('created_at', $date->toDateString())->count();
            $dayRevenue = Order::whereDate('created_at', $date->toDateString())->where('status', 'Delivered')->sum('amount');
            
            $trendData[] = [
                'label' => $dayLabel,
                'orders' => $dayOrders,
                'revenue' => round($dayRevenue, 2),
            ];
        }

        // 3. Donut Chart (Status breakdown)
        $statuses = ['Preparing' => 0, 'On the way' => 0, 'Delivered' => 0, 'Cancelled' => 0];
        $dbStatuses = Order::select('status', DB::raw('count(*) as count'))
            ->groupBy('status')
            ->pluck('count', 'status')
            ->toArray();

        foreach ($dbStatuses as $status => $count) {
            if (array_key_exists($status, $statuses)) {
                $statuses[$status] = $count;
            }
        }

        // 4. Recent 10 Orders
        $recentOrders = Order::orderBy('created_at', 'desc')->take(10)->get()->map(function($o) {
            return [
                'order_code' => $o->order_code,
                'customer_name' => $o->customer_name,
                'restaurant_name' => $o->restaurant_name,
                'amount' => (float)$o->amount,
                'status' => $o->status,
                'time' => $o->created_at ? $o->created_at->diffForHumans() : 'just now'
            ];
        });

        return response()->json([
            'status' => 'success',
            'kpis' => $kpis,
            'trend' => $trendData,
            'statuses' => $statuses,
            'recent' => $recentOrders
        ]);
    }

    private function calculateKpi($query, $oneWeekAgo, $twoWeeksAgo, $dateColumn = 'created_at', $sumColumn = null)
    {
        $q1 = clone $query;
        $q2 = clone $query;

        // Current week value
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
