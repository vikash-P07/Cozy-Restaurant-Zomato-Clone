<?php

namespace App\Repositories\Interfaces;

interface DashboardRepositoryInterface
{
    public function getKpiStats();
    public function getRevenueChartStats(string $period);
    public function getOrderStatusStats();
    public function getRecentOrders(int $limit);
}
