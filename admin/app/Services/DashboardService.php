<?php

namespace App\Services;

use App\Repositories\Interfaces\DashboardRepositoryInterface;
use Illuminate\Support\Facades\Cache;

class DashboardService
{
    protected $dashboardRepository;

    public function __construct(DashboardRepositoryInterface $dashboardRepository)
    {
        $this->dashboardRepository = $dashboardRepository;
    }

    public function getKpiStats()
    {
        return Cache::remember('dashboard_kpi_stats', 60, function () {
            return $this->dashboardRepository->getKpiStats();
        });
    }

    public function getRevenueChartStats(string $period)
    {
        return Cache::remember("dashboard_revenue_chart_stats_{$period}", 60, function () use ($period) {
            return $this->dashboardRepository->getRevenueChartStats($period);
        });
    }

    public function getOrderStatusStats()
    {
        return Cache::remember('dashboard_order_status_stats', 60, function () {
            return $this->dashboardRepository->getOrderStatusStats();
        });
    }

    public function getRecentOrders(int $limit = 10)
    {
        return Cache::remember("dashboard_recent_orders_{$limit}", 60, function () use ($limit) {
            return $this->dashboardRepository->getRecentOrders($limit);
        });
    }

    public static function clearCache()
    {
        Cache::forget('dashboard_kpi_stats');
        Cache::forget('dashboard_revenue_chart_stats_weekly');
        Cache::forget('dashboard_revenue_chart_stats_monthly');
        Cache::forget('dashboard_order_status_stats');
        Cache::forget('dashboard_recent_orders_10');
    }
}
