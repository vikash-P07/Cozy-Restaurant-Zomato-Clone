<?php

// Boot Laravel environment
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Hash;

echo "=======================================================\n";
echo "  SETTING UP STRICT 1-1-1 DATA READY FOR ALL 3 APPS\n";
echo "=======================================================\n\n";

DB::statement('SET FOREIGN_KEY_CHECKS=0;');

// 1. Truncate all non-essential and transactional tables
$tablesToTruncate = [
    'orders',
    'order_items',
    'order_status_history',
    'live_locations',
    
    'restaurants',
    'restaurant_users',
    'restaurant_documents',
    'restaurant_bank_accounts',
    'restaurant_images',
    'restaurant_locations',
    'restaurant_settings',
    
    'delivery_partners',
    'rider_documents',
    'vehicle_documents',
    'vehicles',
    'bank_accounts',
    
    'wallets',
    'wallet_transactions',
    'earnings',
    'settlements',
    'withdraw_requests',
    'tips',
    'bonuses',
    'reward_points',
    
    'addresses',
    'user_settings',
    'devices',
    'otp_verifications',
    'user_sessions',
    'admin_login_histories',
    
    'reviews',
    'review_replies',
    'review_reports',
    'ratings',
    
    'notifications',
    'notification_reads',
    
    'support_tickets',
    'complaints',
    'complaint_messages',
    
    'documents',
    'document_histories',
    
    'users'
];

foreach ($tablesToTruncate as $table) {
    if (Schema::hasTable($table)) {
        DB::table($table)->truncate();
        echo "✓ Truncated table: {$table}\n";
    }
}

DB::statement('SET FOREIGN_KEY_CHECKS=1;');

echo "\n--- CREATING FULLY APPROVED 1-1-1 USERS & ACCOUNTS ---\n";

$password = Hash::make('password');

function buildInsertData($table, $data) {
    $existingColumns = Schema::getColumnListing($table);
    $filtered = [];
    foreach ($data as $key => $val) {
        if (in_array($key, $existingColumns)) {
            $filtered[$key] = $val;
        }
    }
    return $filtered;
}

// 1. ADMIN USER
$adminData = buildInsertData('users', [
    'name' => 'Super Admin',
    'email' => 'admin@fooddash.com',
    'phone' => '9000000001',
    'password' => $password,
    'role' => 'admin',
    'status' => 'active',
    'email_verified_at' => now(),
    'created_at' => now(),
    'updated_at' => now(),
]);
$adminId = DB::table('users')->insertGetId($adminData);
echo "✓ 1. Admin User Created: admin@fooddash.com / password\n";

// 2. CUSTOMER USER
$customerData = buildInsertData('users', [
    'name' => 'Rahul Customer',
    'email' => 'customer@cozy.com',
    'phone' => '9000000002',
    'password' => $password,
    'role' => 'customer',
    'status' => 'active',
    'email_verified_at' => now(),
    'created_at' => now(),
    'updated_at' => now(),
]);
$customerId = DB::table('users')->insertGetId($customerData);
echo "✓ 2. Customer User Created: customer@cozy.com / password\n";

// 3. RESTAURANT OWNER & RESTAURANT
$restUserData = buildInsertData('users', [
    'name' => 'Restaurant Owner',
    'email' => 'restaurant@cozy.com',
    'phone' => '9876543210',
    'password' => $password,
    'role' => 'restaurant',
    'status' => 'active',
    'email_verified_at' => now(),
    'created_at' => now(),
    'updated_at' => now(),
]);
$restUserId = DB::table('users')->insertGetId($restUserData);

$rawRestaurantData = [
    'name' => 'Cozy Restaurant',
    'owner_name' => 'Restaurant Owner',
    'owner_email' => 'restaurant@cozy.com',
    'owner_phone' => '9876543210',
    'phone' => '9876543210',
    'status' => 'Active',
    'is_active' => 1,
    'verification_status' => 'approved',
    'address' => '123 Food Street, Connaught Place, New Delhi',
    'created_at' => now(),
    'updated_at' => now(),
];
$restaurantData = buildInsertData('restaurants', $rawRestaurantData);
$restaurantId = DB::table('restaurants')->insertGetId($restaurantData);

if (Schema::hasTable('restaurant_users')) {
    $restUserDataJoin = buildInsertData('restaurant_users', [
        'restaurant_id' => $restaurantId,
        'user_id' => $restUserId,
        'name' => 'Restaurant Owner',
        'email' => 'restaurant@cozy.com',
        'phone' => '9876543210',
        'password' => $password,
        'role' => 'owner',
        'status' => 'Active',
        'created_at' => now(),
        'updated_at' => now(),
    ]);
    DB::table('restaurant_users')->insert($restUserDataJoin);
}
echo "✓ 3. Restaurant & Owner Created: restaurant@cozy.com / password\n";

// 4. DELIVERY PARTNER (RIDER)
$riderUserData = buildInsertData('users', [
    'name' => 'Rahul Sharma (Rider)',
    'email' => 'rider@cozy.com',
    'phone' => '9988776655',
    'password' => $password,
    'role' => 'delivery',
    'status' => 'active',
    'email_verified_at' => now(),
    'created_at' => now(),
    'updated_at' => now(),
]);
$riderUserId = DB::table('users')->insertGetId($riderUserData);

$rawRiderData = [
    'user_id' => $riderUserId,
    'name' => 'Rahul Sharma (Rider)',
    'email' => 'rider@cozy.com',
    'phone' => '9988776655',
    'status' => 'Active',
    'kyc_status' => 'Approved',
    'verification_status' => 'Approved',
    'is_online' => 1,
    'vehicle_type' => 'Bike',
    'created_at' => now(),
    'updated_at' => now(),
];
$riderData = buildInsertData('delivery_partners', $rawRiderData);
$riderId = DB::table('delivery_partners')->insertGetId($riderData);
echo "✓ 4. Delivery Partner Created: rider@cozy.com / password\n";

// 5. Clear Application Caches
echo "\n--- CLEARING APPLICATION CACHE ---\n";
try {
    \Illuminate\Support\Facades\Artisan::call('cache:clear');
    \Illuminate\Support\Facades\Artisan::call('config:clear');
    \Illuminate\Support\Facades\Artisan::call('route:clear');
    \Illuminate\Support\Facades\Artisan::call('view:clear');
    echo "✓ All Laravel caches cleared\n";
} catch (\Exception $e) {
    echo "Cache error: " . $e->getMessage() . "\n";
}

if (class_exists('App\Services\DashboardService')) {
    \App\Services\DashboardService::clearCache();
    echo "✓ Dashboard KPI cache cleared\n";
}

echo "\n=======================================================\n";
echo "  1-1-1 SETUP COMPLETED SUCCESSFULLY\n";
echo "=======================================================\n";
