<?php

// Boot Laravel framework environment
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
use App\Models\OrderItem;
use App\Models\OrderStatusHistory;
use App\Models\FoodCategory;
use App\Models\Food;
use App\Models\FoodVariant;
use App\Models\FoodAddon;
use App\Models\Address;
use App\Models\Wallet;
use App\Models\WalletTransaction;
use App\Models\Review;
use App\Models\ReviewReply;
use App\Models\Coupon;
use App\Models\Notification;
use App\Models\AppSetting;
use App\Models\Earning;
use App\Models\Settlement;
use App\Models\LiveLocation;
use App\Models\ActivityLog;

echo "=== BUILDING COMPLETE PRODUCTION DEMO ENVIRONMENT ===\n\n";

DB::statement('SET FOREIGN_KEY_CHECKS=0;');

// Wipe existing demo tables
$tablesToTruncate = [
    'orders', 'order_items', 'order_status_history', 'live_locations',
    'restaurants', 'restaurant_users', 'restaurant_documents', 'restaurant_bank_accounts', 'restaurant_images', 'restaurant_locations', 'restaurant_settings',
    'delivery_partners', 'rider_documents', 'vehicle_documents', 'vehicles', 'bank_accounts',
    'wallets', 'wallet_transactions', 'earnings', 'settlements', 'withdraw_requests', 'tips', 'bonuses', 'reward_points',
    'addresses', 'user_settings', 'devices', 'otp_verifications', 'user_sessions', 'admin_login_histories',
    'reviews', 'review_replies', 'review_reports', 'ratings',
    'notifications', 'notification_reads',
    'support_tickets', 'complaints', 'complaint_messages',
    'activity_logs', 'audit_logs',
    'food_categories', 'foods', 'food_variants', 'food_addons', 'coupons'
];

foreach ($tablesToTruncate as $table) {
    if (Schema::hasTable($table)) {
        DB::table($table)->truncate();
    }
}

// Clear all non-admin users
if (Schema::hasTable('users')) {
    DB::table('users')->truncate();
}
if (Schema::hasTable('admins')) {
    DB::table('admins')->truncate();
}

DB::statement('SET FOREIGN_KEY_CHECKS=1;');

// -----------------------------------------------------------------------------
// 1. SUPER ADMIN ACCOUNT
// -----------------------------------------------------------------------------
$adminUser = User::create([
    'name' => 'COZY Super Admin',
    'email' => 'admin@cozy.com',
    'phone' => '+91 98000 00000',
    'role' => 'admin',
    'status' => 'active',
    'password' => Hash::make('Admin@123'),
    'is_phone_verified' => true,
    'is_email_verified' => true,
    'email_verified_at' => now(),
]);

if (Schema::hasTable('admins')) {
    DB::table('admins')->insert([
        'name' => 'COZY Super Admin',
        'email' => 'admin@cozy.com',
        'password' => Hash::make('Admin@123'),
        'role' => 'super_admin',
        'status' => 'active',
        'created_at' => now(),
        'updated_at' => now()
    ]);
}

echo "✓ Created Super Admin Account: admin@cozy.com\n";

// -----------------------------------------------------------------------------
// 2. CUSTOMER ACCOUNT (Rahul Sharma)
// -----------------------------------------------------------------------------
$customer = User::create([
    'name' => 'Rahul Sharma',
    'email' => 'customer@cozy.com',
    'phone' => '+91 98765 43210',
    'country_code' => '+91',
    'role' => 'customer',
    'status' => 'active',
    'avatar' => 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
    'profile_photo' => 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
    'password' => Hash::make('Customer@123'),
    'is_phone_verified' => true,
    'is_email_verified' => true,
    'email_verified_at' => now(),
    'last_login' => now(),
]);

// Saved Addresses (Piplani, Bhopal)
$homeAddress = Address::create([
    'user_id' => $customer->id,
    'title' => 'Home',
    'address_line_1' => 'House 45, Sector B',
    'address_line_2' => 'Piplani, BHEL',
    'city' => 'Bhopal',
    'state' => 'Madhya Pradesh',
    'country' => 'India',
    'pincode' => '462022',
    'latitude' => 23.2392,
    'longitude' => 77.4688,
    'is_default' => true,
]);

$officeAddress = Address::create([
    'user_id' => $customer->id,
    'title' => 'Office',
    'address_line_1' => 'Block 3, Commercial Complex',
    'address_line_2' => 'Indrapuri C-Sector',
    'city' => 'Bhopal',
    'state' => 'Madhya Pradesh',
    'country' => 'India',
    'pincode' => '462022',
    'latitude' => 23.2335,
    'longitude' => 77.4645,
    'is_default' => false,
]);

// Customer Wallet (₹500) & Reward Points (250)
$customerWallet = Wallet::create([
    'user_id' => $customer->id,
    'balance' => 500.00
]);

$customerWallet->credit(500.00, 'Welcome Bonus & Money Added');

if (Schema::hasTable('reward_points')) {
    DB::table('reward_points')->insert([
        'rider_id' => $customer->id,
        'points' => 250,
        'created_at' => now(),
        'updated_at' => now()
    ]);
}

echo "✓ Created Customer Account: customer@cozy.com (Wallet: ₹500, Points: 250)\n";

// -----------------------------------------------------------------------------
// 3. RESTAURANT ACCOUNT (Spice Garden Restaurant / Amit Verma)
// -----------------------------------------------------------------------------
$restaurantOwner = User::create([
    'name' => 'Amit Verma',
    'email' => 'restaurant@cozy.com',
    'phone' => '+91 98765 43211',
    'role' => 'restaurant_owner',
    'status' => 'active',
    'password' => Hash::make('Restaurant@123'),
    'is_phone_verified' => true,
    'is_email_verified' => true,
]);

$restaurant = Restaurant::create([
    'name' => 'Spice Garden Restaurant',
    'logo' => 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=300',
    'cuisine_type' => 'North Indian, Chinese, Italian, Desserts, Beverages',
    'city' => 'Bhopal',
    'address' => 'Plot 12, Indrapuri C-Sector, BHEL, Bhopal - 462022',
    'commission_rate' => 15.00,
    'rating' => 4.8,
    'status' => 'Active',
    'owner_name' => 'Amit Verma',
    'owner_phone' => '+91 98765 43211',
    'owner_email' => 'restaurant@cozy.com',
    'bank_name' => 'HDFC Bank',
    'bank_account' => '50100203040506',
    'bank_ifsc' => 'HDFC0000102',
    'fssai_license' => '12345678901234',
    'gst_certificate' => '23AAAAA1234A1Z5',
    'pan_card' => 'ABCDE1234F',
    'fssai_status' => 'Approved',
    'gst_status' => 'Approved',
    'pan_status' => 'Approved',
    'bank_status' => 'Approved',
]);

if (Schema::hasTable('restaurant_locations')) {
    DB::table('restaurant_locations')->insert([
        'restaurant_id' => $restaurant->id,
        'latitude' => 23.2335,
        'longitude' => 77.4645,
        'address' => 'Plot 12, Indrapuri C-Sector, BHEL, Bhopal - 462022',
        'city' => 'Bhopal',
        'pincode' => '462022',
        'delivery_radius' => 10.00,
        'created_at' => now(),
        'updated_at' => now()
    ]);
}

if (Schema::hasTable('restaurant_users')) {
    DB::table('restaurant_users')->insert([
        'restaurant_id' => $restaurant->id,
        'name' => 'Amit Verma',
        'email' => 'restaurant@cozy.com',
        'phone' => '+91 98765 43211',
        'status' => 'Active',
        'created_at' => now(),
        'updated_at' => now()
    ]);
}

echo "✓ Created Restaurant Account: restaurant@cozy.com (Spice Garden Restaurant)\n";

// -----------------------------------------------------------------------------
// 4. MENU GENERATION (10 CATEGORIES x 10 FOODS = 100 FOOD ITEMS)
// -----------------------------------------------------------------------------
$categoriesData = [
    ['name' => 'Starters & Tandoor', 'desc' => 'Sizzling tandoori starters and crispy finger foods.'],
    ['name' => 'Gourmet Burgers', 'desc' => 'Cheesy handcrafted burgers with special house sauces.'],
    ['name' => 'Wood-Fired Pizzas', 'desc' => 'Artisanal stone-baked thin crust pizzas.'],
    ['name' => 'North Indian Main Course', 'desc' => 'Rich aromatic curries and butter naans.'],
    ['name' => 'Biryani & Rice Specialties', 'desc' => 'Slow-cooked dum biryanis with fragrant spices.'],
    ['name' => 'Pan-Asian & Chinese', 'desc' => 'Wok-tossed Manchurian, Hakka noodles, and momos.'],
    ['name' => 'Sides & Garlic Breads', 'desc' => 'Loaded fries, cheese garlic breads, and dips.'],
    ['name' => 'Desserts & Sweets', 'desc' => 'Decadent sizzling brownies, sundaes, and gulab jamun.'],
    ['name' => 'Cold Beverages & Mocktails', 'desc' => 'Chilled shakes, iced teas, and fizzy mocktails.'],
    ['name' => 'Artisan Coffee & Tea', 'desc' => 'Freshly brewed cappuccino, espresso, and kulhad chai.']
];

$foodCount = 0;
foreach ($categoriesData as $cIdx => $cData) {
    $category = FoodCategory::create([
        'restaurant_id' => $restaurant->id,
        'name' => $cData['name'],
        'description' => $cData['desc'],
    ]);

    for ($i = 1; $i <= 10; $i++) {
        $foodCount++;
        $mrp = rand(150, 600);
        $sellingPrice = round($mrp * 0.85, 2);
        $isVeg = ($cIdx % 2 === 0) ? true : ($i % 2 === 0);

        $food = Food::create([
            'restaurant_id' => $restaurant->id,
            'food_category_id' => $category->id,
            'name' => "{$category->name} Deluxe #{$i}",
            'description' => "House signature {$category->name} prepared using fresh organic ingredients.",
            'price' => $sellingPrice,
            'discount_price' => $mrp,
            'preparation_time' => 20,
            'gst' => 5.00,
            'packing_charges' => 15.00,
            'image' => 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300',
            'is_veg' => $isVeg,
            'is_available' => true,
        ]);

        // Add 2 variants for each food
        if (Schema::hasTable('food_variants')) {
            DB::table('food_variants')->insert([
                [
                    'food_id' => $food->id,
                    'name' => 'Regular Portion',
                    'price' => $sellingPrice,
                    'created_at' => now(),
                    'updated_at' => now()
                ],
                [
                    'food_id' => $food->id,
                    'name' => 'Large / Jumbo Portion',
                    'price' => $sellingPrice + 75.00,
                    'created_at' => now(),
                    'updated_at' => now()
                ]
            ]);
        }

        // Add 2 addons for each food
        if (Schema::hasTable('food_addons')) {
            DB::table('food_addons')->insert([
                [
                    'food_id' => $food->id,
                    'name' => 'Extra Gourmet Cheese',
                    'price' => 50.00,
                    'created_at' => now(),
                    'updated_at' => now()
                ],
                [
                    'food_id' => $food->id,
                    'name' => 'Signature Spicy Sauce',
                    'price' => 30.00,
                    'created_at' => now(),
                    'updated_at' => now()
                ]
            ]);
        }
    }
}

echo "✓ Created 10 Categories and 100 Food Items with Variants & Addons.\n";

// -----------------------------------------------------------------------------
// 5. DELIVERY PARTNER ACCOUNT (Rohit Yadav)
// -----------------------------------------------------------------------------
$riderUser = User::create([
    'name' => 'Rohit Yadav',
    'email' => 'delivery@cozy.com',
    'phone' => '+91 98765 43212',
    'role' => 'delivery_partner',
    'status' => 'active',
    'password' => Hash::make('Delivery@123'),
    'is_phone_verified' => true,
    'is_email_verified' => true,
]);

$rider = DeliveryPartner::create([
    'name' => 'Rohit Yadav',
    'avatar' => 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
    'phone' => '+91 98765 43212',
    'email' => 'delivery@cozy.com',
    'vehicle_type' => 'Motorcycle',
    'vehicle_number' => 'MP04AB1234',
    'rc_number' => 'RC-MP04-20261234',
    'insurance_status' => 'valid',
    'kyc_status' => 'Approved',
    'status' => 'Active',
    'rating' => 4.9,
    'aadhaar_number' => '9876 5432 1098',
    'driving_license' => 'DL-MP04-2022001',
]);

if (Schema::hasTable('live_locations')) {
    LiveLocation::create([
        'delivery_partner_id' => $rider->id,
        'latitude' => 23.2350,
        'longitude' => 77.4650,
        'heading' => 90.0,
        'speed' => 25.0,
        'updated_at' => now()
    ]);
}

echo "✓ Created Delivery Partner Account: delivery@cozy.com (Rohit Yadav)\n";

// -----------------------------------------------------------------------------
// 6. COUPON CONFIGURATION
// -----------------------------------------------------------------------------
$coupon = Coupon::create([
    'code' => 'COZY50',
    'discount_type' => 'percent',
    'discount_value' => 50.00,
    'min_order_value' => 199.00,
    'max_discount_cap' => 120.00,
    'valid_from' => now()->subDays(5),
    'valid_to' => now()->addDays(30),
    'usage_limit' => 1000,
    'usage_count' => 15,
    'is_active' => true
]);

// -----------------------------------------------------------------------------
// 7. ORDERS & TIMELINE LIFECYCLE
// -----------------------------------------------------------------------------
$sampleFoods = Food::take(5)->get();

$orderStatuses = [
    Order::STATUS_DELIVERED,
    Order::STATUS_DELIVERED,
    Order::STATUS_DELIVERED,
    Order::STATUS_ON_THE_WAY,
    Order::STATUS_PICKED_UP,
    Order::STATUS_PREPARING,
    Order::STATUS_ACCEPTED,
    Order::STATUS_PENDING,
    Order::STATUS_CANCELLED,
    Order::STATUS_REFUNDED
];

$orderCount = 0;
foreach ($orderStatuses as $idx => $st) {
    $orderCount++;
    $createdTime = now()->subDays(10 - $idx)->subHours(rand(1, 10));
    
    $subtotal = 420.00;
    $deliveryFee = 40.00;
    $platformFee = 5.00;
    $tax = 21.00;
    $discount = 50.00;
    $grandTotal = $subtotal + $deliveryFee + $platformFee + $tax - $discount;

    $order = Order::create([
        'order_code' => 'COZY-' . (20000 + $orderCount),
        'customer_id' => $customer->id,
        'restaurant_id' => $restaurant->id,
        'delivery_partner_id' => in_array($st, [Order::STATUS_PENDING, Order::STATUS_CANCELLED]) ? null : $rider->id,
        'customer_name' => $customer->name,
        'restaurant_name' => $restaurant->name,
        'delivery_partner_name' => in_array($st, [Order::STATUS_PENDING, Order::STATUS_CANCELLED]) ? null : $rider->name,
        'amount' => $grandTotal,
        'subtotal' => $subtotal,
        'status' => $st,
        'eta' => $st === Order::STATUS_DELIVERED ? 'N/A' : '25 mins',
        'payment_method' => $idx % 2 === 0 ? 'Online (Razorpay)' : 'Cash on Delivery',
        'payment_status' => in_array($st, [Order::STATUS_DELIVERED, Order::STATUS_REFUNDED]) ? 'Paid' : 'Pending',
        'delivery_address' => 'House 45, Sector B, Piplani, BHEL, Bhopal - 462022',
        'coupon_code' => 'COZY50',
        'discount_amount' => $discount,
        'refund_status' => $st === Order::STATUS_REFUNDED ? 'Approved' : 'None',
        'refund_amount' => $st === Order::STATUS_REFUNDED ? $grandTotal : 0.00,
        'refund_reason' => $st === Order::STATUS_REFUNDED ? 'Cancelled by customer before preparation' : null,
        'city' => 'Bhopal',
        'latitude' => 23.2392,
        'longitude' => 77.4688,
        'created_at' => $createdTime,
        'updated_at' => $createdTime->copy()->addMinutes(30)
    ]);

    // Add 2 order items
    foreach ($sampleFoods->take(2) as $f) {
        OrderItem::create([
            'order_id' => $order->id,
            'food_id' => $f->id,
            'name' => $f->name,
            'quantity' => 1,
            'price' => $f->price,
            'created_at' => $createdTime,
            'updated_at' => $createdTime
        ]);
    }

    // Status Timeline Logging
    OrderStatusHistory::create([
        'order_id' => $order->id,
        'status' => Order::STATUS_PENDING,
        'note' => 'Order placed successfully.',
        'actor' => 'customer',
        'created_at' => $createdTime
    ]);

    if ($st !== Order::STATUS_PENDING) {
        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => Order::STATUS_ACCEPTED,
            'note' => 'Order accepted by Spice Garden Restaurant.',
            'actor' => 'restaurant',
            'created_at' => $createdTime->copy()->addMinutes(2)
        ]);
    }

    if (in_array($st, [Order::STATUS_DELIVERED, Order::STATUS_ON_THE_WAY, Order::STATUS_PICKED_UP, Order::STATUS_PREPARING])) {
        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => Order::STATUS_PREPARING,
            'note' => 'Food preparation started by chef.',
            'actor' => 'restaurant',
            'created_at' => $createdTime->copy()->addMinutes(6)
        ]);
    }

    if ($st === Order::STATUS_DELIVERED) {
        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => Order::STATUS_DELIVERED,
            'note' => 'Order delivered by Rohit Yadav.',
            'actor' => 'driver',
            'created_at' => $createdTime->copy()->addMinutes(28)
        ]);
    }
}

echo "✓ Created {$orderCount} Realistic Orders covering full order lifecycle.\n";

// -----------------------------------------------------------------------------
// 8. REVIEWS & REPLIES
// -----------------------------------------------------------------------------
$review = Review::create([
    'restaurant_id' => $restaurant->id,
    'customer_id' => $customer->id,
    'order_id' => 1,
    'rating' => 5.0,
    'food_rating' => 5,
    'delivery_rating' => 5,
    'packaging_rating' => 5,
    'comment' => 'Outstanding food and super-fast delivery! The pizza was crispy and delicious.',
    'photos' => ['https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300']
]);

if (Schema::hasTable('review_replies')) {
    DB::table('review_replies')->insert([
        'review_id' => $review->id,
        'restaurant_id' => $restaurant->id,
        'reply' => 'Thank you Rahul! We look forward to serving you again soon.',
        'created_at' => now(),
        'updated_at' => now()
    ]);
}

// -----------------------------------------------------------------------------
// 9. NOTIFICATIONS & CACHE CLEARING
// -----------------------------------------------------------------------------
Notification::create([
    'title' => 'Order Confirmed!',
    'message' => 'Your order #COZY-20001 from Spice Garden Restaurant has been confirmed.',
    'target_audience' => 'all_customers',
    'status' => 'sent',
    'sent_count' => 1,
    'created_by' => 'COZY Super Admin'
]);

if (class_exists('App\Services\DashboardService')) {
    \App\Services\DashboardService::clearCache();
}
\Illuminate\Support\Facades\Artisan::call('cache:clear');

echo "\n=== DEMO ENVIRONMENT CREATED SUCCESSFULLY ===\n";
