<?php

// Boot Laravel
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Carbon;
use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Order;
use App\Models\Role;
use App\Models\Permission;
use App\Models\Coupon;
use App\Models\ActivityLog;

echo "Starting clean database seed for business demo data...\n";

// Disable foreign key checks so we can truncate safely
DB::statement('SET FOREIGN_KEY_CHECKS=0;');

// Truncate tables to get a clean slate
$tables = [
    'orders',
    'order_items',
    'restaurants',
    'delivery_partners',
    'coupons',
    'activity_logs',
    'food_categories',
    'foods',
    'users',
    'roles',
    'permissions',
    'role_has_permissions',
    'role_permissions'
];

foreach ($tables as $table) {
    if (Schema::hasTable($table)) {
        DB::table($table)->truncate();
        echo "Truncated table: $table\n";
    }
}

DB::statement('SET FOREIGN_KEY_CHECKS=1;');

// Now run the seeder logic
// 1. Seed Roles & Permissions
$modules = [
    'Dashboard' => ['view_dashboard'],
    'User Management' => ['view_users', 'edit_users', 'suspend_users', 'delete_users'],
    'Restaurant Approval' => ['view_approvals', 'verify_kyc', 'approve_restaurants', 'reject_restaurants'],
    'Delivery Partner' => ['view_drivers', 'verify_driver_kyc', 'suspend_drivers'],
    'Orders' => ['view_orders', 'update_order_status', 'refund_orders'],
    'Finance' => ['view_finance', 'update_commissions', 'download_invoices'],
    'Promotions' => ['manage_coupons', 'manage_campaigns'],
    'Analytics' => ['view_analytics'],
];

$permissionsList = [];
foreach ($modules as $module => $perms) {
    foreach ($perms as $perm) {
        $permissionsList[] = Permission::create([
            'name' => $perm,
            'module' => $module,
            'description' => 'Allows user to ' . str_replace('_', ' ', $perm)
        ]);
    }
}

$superAdminRole = Role::create([
    'name' => 'Super Admin',
    'description' => 'Full system administrator privileges'
]);

$managerRole = Role::create([
    'name' => 'Operations Manager',
    'description' => 'Manage orders, approvals and drivers'
]);

// Assign some permissions to Operations Manager
$managerRole->permissions()->attach(
    Permission::whereIn('module', ['Dashboard', 'Restaurant Approval', 'Delivery Partner', 'Orders'])->pluck('id')
);

// 2. Create Admin Users
$admin = User::create([
    'name' => 'Super Admin',
    'email' => 'admin@fooddash.com',
    'phone' => '+91 98765 43210',
    'role' => 'admin',
    'status' => 'active',
    'role_id' => $superAdminRole->id,
    'password' => Hash::make('password'),
]);

$manager = User::create([
    'name' => 'Operations Manager',
    'email' => 'manager@fooddash.com',
    'phone' => '+91 99999 88888',
    'role' => 'admin',
    'status' => 'active',
    'role_id' => $managerRole->id,
    'password' => Hash::make('password'),
]);

// Also sync with admin table
if (Schema::hasTable('admins')) {
    DB::statement('SET FOREIGN_KEY_CHECKS=0;');
    if (Schema::hasTable('admin_login_histories')) {
        DB::table('admin_login_histories')->truncate();
    }
    DB::table('admins')->truncate();
    DB::table('admins')->insert([
        [
            'name' => 'Super Admin',
            'email' => 'admin@fooddash.com',
            'password' => Hash::make('password'),
            'role' => 'super_admin',
            'status' => 'active',
            'created_at' => now(),
            'updated_at' => now()
        ],
        [
            'name' => 'Operations Manager',
            'email' => 'manager@fooddash.com',
            'password' => Hash::make('password'),
            'role' => 'operations_manager',
            'status' => 'active',
            'created_at' => now(),
            'updated_at' => now()
        ],
        [
            'name' => 'Food Delivery Admin',
            'email' => 'admin@fooddelivery.com',
            'password' => Hash::make('Admin@123'),
            'role' => 'super_admin',
            'status' => 'active',
            'created_at' => now(),
            'updated_at' => now()
        ]
    ]);
    DB::statement('SET FOREIGN_KEY_CHECKS=1;');
}

// 3. Create Customers (Users)
$customersData = [
    ['name' => 'Amit Verma', 'email' => 'amit@gmail.com', 'phone' => '+91 91234 56780', 'status' => 'active'],
    ['name' => 'Neha Sharma', 'email' => 'neha@gmail.com', 'phone' => '+91 98765 12345', 'status' => 'active'],
    ['name' => 'Rohan Sen', 'email' => 'rohan@gmail.com', 'phone' => '+91 95432 10987', 'status' => 'active'],
    ['name' => 'Priya Patel', 'email' => 'priya@gmail.com', 'phone' => '+91 90123 45678', 'status' => 'active'],
    ['name' => 'Sanjay Singh', 'email' => 'sanjay@gmail.com', 'phone' => '+91 96543 21098', 'status' => 'blocked'],
];

$customers = [];
foreach ($customersData as $cust) {
    $customers[] = User::create([
        'name' => $cust['name'],
        'email' => $cust['email'],
        'phone' => $cust['phone'],
        'role' => 'customer',
        'status' => $cust['status'],
        'password' => Hash::make('password'),
    ]);
}

// Additional random customers for stats
for ($i = 1; $i <= 50; $i++) {
    $customers[] = User::create([
        'name' => 'Customer ' . $i,
        'email' => 'customer' . $i . '@fooddash.com',
        'phone' => '+91 99000 ' . str_pad($i, 5, '0', STR_PAD_LEFT),
        'role' => 'customer',
        'status' => rand(1, 10) <= 9 ? 'active' : 'blocked',
        'password' => Hash::make('password'),
        'created_at' => Carbon::now()->subDays(rand(1, 30))
    ]);
}

// 4. Create Restaurants
$restaurantsData = [
    [
        'name' => 'Spicy Burger Joint', 'logo' => '🍔', 'cuisine_type' => 'Fast Food',
        'city' => 'Mumbai', 'commission_rate' => 15.00, 'rating' => 4.5, 'status' => 'Active',
        'owner_name' => 'Vikram Seth', 'owner_phone' => '+91 98222 11111', 'owner_email' => 'vikram@spicyburger.com',
        'bank_name' => 'HDFC Bank', 'bank_account' => '50100203040506', 'bank_ifsc' => 'HDFC0000102',
        'fssai_license' => 'FSSAI-12223000912', 'gst_certificate' => 'GST-27AAAAA1111A1Z1', 'pan_card' => 'ABCDE1234F',
        'fssai_status' => 'Approved', 'gst_status' => 'Approved', 'pan_status' => 'Approved', 'bank_status' => 'Approved'
    ],
    [
        'name' => "Mama's Pizzeria", 'logo' => '🍕', 'cuisine_type' => 'Italian',
        'city' => 'Mumbai', 'commission_rate' => 12.00, 'rating' => 4.8, 'status' => 'Active',
        'owner_name' => 'Aditya Roy', 'owner_phone' => '+91 98333 22222', 'owner_email' => 'aditya@mamaspizza.com',
        'bank_name' => 'ICICI Bank', 'bank_account' => '000401020304', 'bank_ifsc' => 'ICIC0000004',
        'fssai_license' => 'FSSAI-12223000888', 'gst_certificate' => 'GST-27BBBBB2222B1Z2', 'pan_card' => 'FGHIJ5678K',
        'fssai_status' => 'Approved', 'gst_status' => 'Approved', 'pan_status' => 'Approved', 'bank_status' => 'Approved'
    ],
    [
        'name' => 'Sushi Master', 'logo' => '🍣', 'cuisine_type' => 'Japanese',
        'city' => 'Delhi', 'commission_rate' => 18.00, 'rating' => 4.2, 'status' => 'Active',
        'owner_name' => 'Kenji Sato', 'owner_phone' => '+91 98444 33333', 'owner_email' => 'kenji@sushimaster.com',
        'bank_name' => 'SBI', 'bank_account' => '10203040506', 'bank_ifsc' => 'SBIN0000300',
        'fssai_license' => 'FSSAI-12223000777', 'gst_certificate' => 'GST-07CCCCC3333C1Z3', 'pan_card' => 'LMNOP9012Q',
        'fssai_status' => 'Approved', 'gst_status' => 'Approved', 'pan_status' => 'Approved', 'bank_status' => 'Approved'
    ],
    [
        'name' => 'Vegan Delight', 'logo' => '🥗', 'cuisine_type' => 'Healthy Food',
        'city' => 'Bangalore', 'commission_rate' => 10.00, 'rating' => 4.6, 'status' => 'Active',
        'owner_name' => 'Kiran Gowda', 'owner_phone' => '+91 98555 44444', 'owner_email' => 'kiran@vegandelight.com',
        'bank_name' => 'Axis Bank', 'bank_account' => '912010020304050', 'bank_ifsc' => 'UTIB0000001',
        'fssai_license' => 'FSSAI-12223000666', 'gst_certificate' => 'GST-29DDDDD4444D1Z4', 'pan_card' => 'RSTUV3456W',
        'fssai_status' => 'Approved', 'gst_status' => 'Approved', 'pan_status' => 'Approved', 'bank_status' => 'Approved'
    ],
    [
        'name' => 'Sweet Waffles', 'logo' => '🧇', 'cuisine_type' => 'Desserts',
        'city' => 'Mumbai', 'commission_rate' => 12.00, 'rating' => 3.5, 'status' => 'Pending',
        'owner_name' => 'Meera Nair', 'owner_phone' => '+91 98666 55555', 'owner_email' => 'meera@waffles.com',
        'bank_name' => 'HDFC Bank', 'bank_account' => '50100203998877', 'bank_ifsc' => 'HDFC0000102',
        'fssai_license' => 'FSSAI-12223000555', 'gst_certificate' => 'GST-27EEEEE5555E1Z5', 'pan_card' => 'XYZAB7890C',
        'fssai_status' => 'Pending', 'gst_status' => 'Pending', 'pan_status' => 'Pending', 'bank_status' => 'Pending'
    ],
    [
        'name' => 'Punjab Grill Cafe', 'logo' => '🍛', 'cuisine_type' => 'North Indian',
        'city' => 'Pune', 'commission_rate' => 15.00, 'rating' => 4.0, 'status' => 'Suspended',
        'owner_name' => 'Gurpreet Singh', 'owner_phone' => '+91 98777 66666', 'owner_email' => 'gurpreet@punjabgrill.com',
        'bank_name' => 'PNB', 'bank_account' => '040302010098', 'bank_ifsc' => 'PUNB0000400',
        'fssai_license' => 'FSSAI-12223000444', 'gst_certificate' => 'GST-27FFFFF6666F1Z6', 'pan_card' => 'CDEFG2345H',
        'fssai_status' => 'Approved', 'gst_status' => 'Approved', 'pan_status' => 'Approved', 'bank_status' => 'Approved'
    ],
];

$restaurants = [];
foreach ($restaurantsData as $res) {
    $restaurants[] = Restaurant::create($res);
}

// Seed Food Categories and Foods per Restaurant
foreach ($restaurants as $res) {
    $cat = \App\Models\FoodCategory::create([
        'restaurant_id' => $res->id,
        'name' => 'Main Menu',
        'description' => 'Standard selection of main course items'
    ]);

    \App\Models\Food::create([
        'restaurant_id' => $res->id,
        'food_category_id' => $cat->id,
        'name' => 'Classic Signature Dish',
        'description' => 'Best-selling house specialty made with local ingredients.',
        'price' => rand(199, 499),
        'is_veg' => rand(0, 1) == 1,
        'is_available' => true
    ]);

    \App\Models\Food::create([
        'restaurant_id' => $res->id,
        'food_category_id' => $cat->id,
        'name' => 'Crispy French Fries',
        'description' => 'Deep fried salted potato finger chips served with ketchup.',
        'price' => 99.00,
        'is_veg' => true,
        'is_available' => true
    ]);
}

// 5. Create Delivery Partners
$partnersData = [
    [
        'name' => 'Rahul Sharma', 'phone' => '+91 99111 22222', 'email' => 'rahul@driver.com',
        'vehicle_type' => 'bike', 'vehicle_number' => 'MH-02-AB-1234', 'rc_number' => 'RC-MH02-12345',
        'insurance_status' => 'valid', 'kyc_status' => 'Approved', 'status' => 'Active', 'rating' => 4.7,
        'aadhaar_number' => '1111 2222 3333', 'driving_license' => 'DL-MH02-2022001'
    ],
    [
        'name' => 'Amit Patel', 'phone' => '+91 99222 33333', 'email' => 'amit@driver.com',
        'vehicle_type' => 'scooter', 'vehicle_number' => 'MH-03-CD-5678', 'rc_number' => 'RC-MH03-56789',
        'insurance_status' => 'valid', 'kyc_status' => 'Approved', 'status' => 'Active', 'rating' => 4.9,
        'aadhaar_number' => '2222 3333 4444', 'driving_license' => 'DL-MH03-2022002'
    ],
    [
        'name' => 'Suresh Kumar', 'phone' => '+91 99333 44444', 'email' => 'suresh@driver.com',
        'vehicle_type' => 'cycle', 'vehicle_number' => 'N/A', 'rc_number' => 'N/A',
        'insurance_status' => 'valid', 'kyc_status' => 'Pending', 'status' => 'Active', 'rating' => 4.1,
        'aadhaar_number' => '3333 4444 5555', 'driving_license' => 'N/A'
    ],
    [
        'name' => 'Vijay Singh', 'phone' => '+91 99444 55555', 'email' => 'vijay@driver.com',
        'vehicle_type' => 'bike', 'vehicle_number' => 'MH-04-EF-9012', 'rc_number' => 'RC-MH04-90120',
        'insurance_status' => 'expired', 'kyc_status' => 'Flagged', 'status' => 'Suspended', 'rating' => 3.8,
        'aadhaar_number' => '4444 5555 6666', 'driving_license' => 'DL-MH04-2022004'
    ],
];

$partners = [];
foreach ($partnersData as $part) {
    $partners[] = DeliveryPartner::create($part);
}

// 6. Seed Coupons
Coupon::create([
    'code' => 'ZOMATONEW',
    'discount_type' => 'percent',
    'discount_value' => 50.00,
    'min_order_value' => 149.00,
    'max_discount_cap' => 100.00,
    'valid_from' => Carbon::now()->subDays(5),
    'valid_to' => Carbon::now()->addDays(25),
    'usage_limit' => 500,
    'usage_count' => 124,
    'is_active' => true
]);

Coupon::create([
    'code' => 'FLAT150',
    'discount_type' => 'flat',
    'discount_value' => 150.00,
    'min_order_value' => 499.00,
    'valid_from' => Carbon::now()->subDays(2),
    'valid_to' => Carbon::now()->addDays(15),
    'usage_limit' => 100,
    'usage_count' => 88,
    'is_active' => true
]);

Coupon::create([
    'code' => 'EXPIRINGSOON',
    'discount_type' => 'percent',
    'discount_value' => 20.00,
    'min_order_value' => 99.00,
    'max_discount_cap' => 50.00,
    'valid_from' => Carbon::now()->subDays(10),
    'valid_to' => Carbon::now()->addDay(),
    'usage_limit' => 1000,
    'usage_count' => 995,
    'is_active' => false
]);

// 7. Seed Orders
$statuses = ['Delivered', 'Delivered', 'Delivered', 'Cancelled', 'Delivered', 'Delivered'];
$etaOptions = ['15 mins', '20 mins', '25 mins', '30 mins', '35 mins'];

for ($i = 0; $i < 150; $i++) {
    $date = Carbon::now()->subDays(rand(0, 30))->subHours(rand(0, 23))->subMinutes(rand(0, 59));
    $cust = $customers[rand(0, count($customers) - 1)];
    $rest = $restaurants[rand(0, count($restaurants) - 3)];
    $part = $partners[rand(0, count($partners) - 2)];
    
    $amount = rand(150, 1200) + (rand(0, 99) / 100);
    $status = $statuses[rand(0, count($statuses) - 1)];
    
    if ($date->isToday() && rand(1, 4) === 1) {
        $status = rand(1, 2) === 1 ? 'Preparing' : 'On the way';
    }

    $refundStatus = 'None';
    $refundAmount = 0.00;
    $refundReason = null;
    if ($status === 'Cancelled' && rand(1, 2) === 1) {
        $refundStatus = rand(1, 3) === 1 ? 'Pending' : (rand(1, 2) === 1 ? 'Approved' : 'Rejected');
        $refundAmount = $amount;
        $refundReason = 'Food quality issue / Delayed delivery';
    }

    $order = Order::create([
        'order_code' => 'COZY-' . rand(1000000, 9999999),
        'customer_id' => $cust->id,
        'restaurant_id' => $rest->id,
        'delivery_partner_id' => $status === 'Preparing' ? null : $part->id,
        'customer_name' => $cust->name,
        'restaurant_name' => $rest->name,
        'delivery_partner_name' => $status === 'Preparing' ? null : $part->name,
        'amount' => $amount,
        'status' => $status,
        'eta' => $status === 'Delivered' ? 'N/A' : $etaOptions[rand(0, count($etaOptions) - 1)],
        'refund_status' => $refundStatus,
        'refund_amount' => $refundAmount,
        'refund_reason' => $refundReason,
        'city' => 'Mumbai',
        'created_at' => $date,
        'updated_at' => $date
    ]);

    // Create 1-3 random items per order using the restaurant's actual foods
    $foodIds = DB::table('foods')->where('restaurant_id', $rest->id)->pluck('id')->toArray();
    $itemCount = rand(1, min(3, count($foodIds) ?: 1));
    for ($j = 0; $j < $itemCount; $j++) {
        $foodId = !empty($foodIds) ? $foodIds[$j] : 1;
        $price = rand(99, 399);
        DB::table('order_items')->insert([
            'order_id' => $order->id,
            'food_id' => $foodId,
            'name' => 'Delicious Food Item ' . ($j + 1),
            'quantity' => rand(1, 2),
            'price' => $price,
            'created_at' => $date,
            'updated_at' => $date
        ]);
    }
}

// Clear the cache to make sure new numbers show up immediately
\App\Services\DashboardService::clearCache();

echo "Database seeded successfully with 150+ orders, restaurants, drivers, and users. Dashboard cache cleared!\n";
