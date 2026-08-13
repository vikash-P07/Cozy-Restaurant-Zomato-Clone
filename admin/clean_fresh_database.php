<?php

// Boot Laravel framework environment
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

echo "=== STARTING DATABASE CLEANUP FOR FRESH START ===\n\n";

// Disable Foreign Key Checks
DB::statement('SET FOREIGN_KEY_CHECKS=0;');

// 1. Tables to completely TRUNCATE and RESET AUTO_INCREMENT
$tablesToTruncate = [
    // Orders & Tracking
    'orders',
    'order_items',
    'order_status_history',
    'live_locations',
    
    // Restaurants & Sub-tables
    'restaurants',
    'restaurant_users',
    'restaurant_documents',
    'restaurant_bank_accounts',
    'restaurant_images',
    'restaurant_locations',
    'restaurant_settings',
    
    // Delivery Partners & Sub-tables
    'delivery_partners',
    'rider_documents',
    'vehicle_documents',
    'vehicles',
    'bank_accounts',
    
    // Wallet & Earnings
    'wallets',
    'wallet_transactions',
    'earnings',
    'settlements',
    'withdraw_requests',
    'tips',
    'bonuses',
    'reward_points',
    
    // Customer Sub-data
    'addresses',
    'user_settings',
    'devices',
    'otp_verifications',
    'user_sessions',
    'admin_login_histories',
    
    // Reviews & Ratings
    'reviews',
    'review_replies',
    'review_reports',
    'ratings',
    
    // Notifications
    'notifications',
    'notification_reads',
    
    // Support & Tickets
    'support_tickets',
    'complaints',
    'complaint_messages',
    
    // Logs & History
    'activity_logs',
    'audit_logs',
    
    // Jobs & Queue
    'jobs',
    'failed_jobs',
    'cache',
    'cache_locks'
];

$deletedCounts = [];

foreach ($tablesToTruncate as $table) {
    if (Schema::hasTable($table)) {
        $countBefore = DB::table($table)->count();
        DB::table($table)->truncate();
        $deletedCounts[$table] = $countBefore;
        echo "✓ Truncated {$table} ({$countBefore} records removed, AUTO_INCREMENT reset to 1)\n";
    }
}

// 2. Delete non-admin Users (Keep Admins only)
if (Schema::hasTable('users')) {
    $custCount = DB::table('users')->where('role', '!=', 'admin')->count();
    DB::table('users')->where('role', '!=', 'admin')->delete();
    $deletedCounts['users (customers/partners)'] = $custCount;
    echo "✓ Deleted {$custCount} customer/partner user records from users table (Admin users preserved)\n";
}

// Re-enable Foreign Key Checks
DB::statement('SET FOREIGN_KEY_CHECKS=1;');

echo "\n=== CLEARING CACHE & QUEUE ===\n";

try {
    \Illuminate\Support\Facades\Artisan::call('cache:clear');
    echo "✓ Application cache cleared\n";
    \Illuminate\Support\Facades\Artisan::call('config:clear');
    echo "✓ Config cache cleared\n";
    \Illuminate\Support\Facades\Artisan::call('route:clear');
    echo "✓ Route cache cleared\n";
    \Illuminate\Support\Facades\Artisan::call('view:clear');
    echo "✓ View cache cleared\n";
} catch (\Exception $e) {
    echo "Cache clear info: " . $e->getMessage() . "\n";
}

// Clear Dashboard Service Cache
if (class_exists('App\Services\DashboardService')) {
    \App\Services\DashboardService::clearCache();
    echo "✓ Dashboard KPI cache cleared\n";
}

echo "\n=== FINAL VALIDATION COUNTS ===\n";

$customersCount = Schema::hasTable('users') ? DB::table('users')->where('role', 'customer')->count() : 0;
$restaurantsCount = Schema::hasTable('restaurants') ? DB::table('restaurants')->count() : 0;
$ridersCount = Schema::hasTable('delivery_partners') ? DB::table('delivery_partners')->count() : 0;
$ordersCount = Schema::hasTable('orders') ? DB::table('orders')->count() : 0;
$reviewsCount = Schema::hasTable('reviews') ? DB::table('reviews')->count() : 0;
$walletsCount = Schema::hasTable('wallets') ? DB::table('wallets')->count() : 0;
$notifsCount = Schema::hasTable('notifications') ? DB::table('notifications')->count() : 0;
$adminsCount = Schema::hasTable('admins') ? DB::table('admins')->count() : (Schema::hasTable('users') ? DB::table('users')->where('role', 'admin')->count() : 0);
$rolesCount = Schema::hasTable('roles') ? DB::table('roles')->count() : 0;
$permissionsCount = Schema::hasTable('permissions') ? DB::table('permissions')->count() : 0;

echo "Customers Count: {$customersCount}\n";
echo "Restaurants Count: {$restaurantsCount}\n";
echo "Delivery Partners Count: {$ridersCount}\n";
echo "Orders Count: {$ordersCount}\n";
echo "Reviews Count: {$reviewsCount}\n";
echo "Wallets Count: {$walletsCount}\n";
echo "Notifications Count: {$notifsCount}\n";
echo "Admins Preserved Count: {$adminsCount}\n";
echo "Roles Preserved Count: {$rolesCount}\n";
echo "Permissions Preserved Count: {$permissionsCount}\n";

echo "\n=== DATABASE CLEANUP COMPLETED SUCCESSFULLY ===\n";
