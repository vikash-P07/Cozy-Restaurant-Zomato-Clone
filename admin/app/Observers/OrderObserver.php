<?php

namespace App\Observers;

use App\Models\Order;
use App\Services\DashboardService;

class OrderObserver
{
    public function created(Order $order): void
    {
        DashboardService::clearCache();
    }

    public function updated(Order $order): void
    {
        DashboardService::clearCache();
    }

    public function deleted(Order $order): void
    {
        DashboardService::clearCache();
    }

    public function restored(Order $order): void
    {
        DashboardService::clearCache();
    }

    public function forceDeleted(Order $order): void
    {
        DashboardService::clearCache();
    }
}
