<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\DashboardService;
use Illuminate\Http\Request;

class DashboardApiController extends Controller
{
    protected $dashboardService;

    public function __construct(DashboardService $dashboardService)
    {
        $this->dashboardService = $dashboardService;
    }

    public function index()
    {
        try {
            $kpis = $this->dashboardService->getKpiStats();
            return response()->json([
                'status' => 'success',
                'data' => $kpis
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'status' => 'error',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function revenueChart(Request $request)
    {
        $period = $request->get('period', 'monthly');
        try {
            $chartData = $this->dashboardService->getRevenueChartStats($period);
            return response()->json([
                'status' => 'success',
                'data' => $chartData
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'status' => 'error',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function orderStatus()
    {
        try {
            $statuses = $this->dashboardService->getOrderStatusStats();
            return response()->json([
                'status' => 'success',
                'data' => $statuses
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'status' => 'error',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function recentOrders(Request $request)
    {
        $limit = (int)$request->get('limit', 10);
        try {
            $formatted = $this->dashboardService->getRecentOrders($limit);
            return response()->json([
                'status' => 'success',
                'data' => $formatted
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'status' => 'error',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function overallOrders(Request $request)
    {
        $status = $request->get('status', 'Delivered');

        $query = \App\Models\Order::query();
        if ($status === 'Cancelled') {
            $query->where('status', 'Cancelled');
        } else {
            $query->where('status', 'Delivered');
        }

        $orders = $query->orderBy('created_at', 'desc')->get()->groupBy(function($item) {
            return $item->created_at ? $item->created_at->format('M d, Y') : now()->format('M d, Y');
        });

        $formatted = [];
        foreach ($orders as $date => $dateOrders) {
            $formattedOrders = $dateOrders->map(function($o) {
                return [
                    'order_id' => $o->id,
                    'order_code' => $o->order_code,
                    'customer_name' => $o->customer_name,
                    'restaurant_name' => $o->restaurant_name,
                    'delivery_partner_name' => $o->delivery_partner_name ?: 'N/A',
                    'amount' => (float)$o->amount,
                    'status' => $o->status
                ];
            })->toArray();

            $formatted[] = [
                'date' => $date,
                'count' => count($formattedOrders),
                'orders' => $formattedOrders
            ];
        }

        return response()->json([
            'status' => 'success',
            'data' => $formatted
        ], 200);
    }
}
