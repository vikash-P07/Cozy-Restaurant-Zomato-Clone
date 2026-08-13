<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

// Clear cache first
\App\Services\DashboardService::clearCache();

$controller = app(\App\Http\Controllers\Api\DashboardApiController::class);

$req = \Illuminate\Http\Request::create('/api/admin/dashboard', 'GET');
$kpiResponse = $controller->index();
echo "KPI Response:\n" . json_encode($kpiResponse->getData(), JSON_PRETTY_PRINT) . "\n\n";

$reqRevenue = \Illuminate\Http\Request::create('/api/admin/dashboard/revenue-chart?period=monthly', 'GET');
$revenueResponse = $controller->revenueChart($reqRevenue);
echo "Revenue Response:\n" . json_encode($revenueResponse->getData(), JSON_PRETTY_PRINT) . "\n\n";

$statusResponse = $controller->orderStatus();
echo "Order Status Response:\n" . json_encode($statusResponse->getData(), JSON_PRETTY_PRINT) . "\n\n";

$reqRecent = \Illuminate\Http\Request::create('/api/admin/dashboard/recent-orders', 'GET');
$recentResponse = $controller->recentOrders($reqRecent);
echo "Recent Orders Response:\n" . json_encode($recentResponse->getData(), JSON_PRETTY_PRINT) . "\n\n";
