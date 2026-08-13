<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Role;
use App\Models\Permission;
use App\Models\Coupon;
use App\Models\ActivityLog;
use App\Models\FoodCategory;
use App\Models\Food;
use App\Models\Address;
use App\Models\Wallet;
use App\Models\WalletTransaction;
use App\Models\Notification;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // ==========================================
        // ENTERPRISE FOUNDATION SEEDERS
        // Run first — these are additive (updateOrInsert, no truncation)
        // ==========================================
        $this->call([
            RolesAndPermissionsSeeder::class,
            CountriesStatesSeeder::class,
            LanguagesSeeder::class,
            CurrenciesSeeder::class,
            CategoriesSeeder::class,
            AppSettingsSeeder::class,
            FaqSeeder::class,
        ]);

        // ==========================================
        // STEP 1: CLEANING DATA (EXCEPT CMS & SETTINGS)
        // ==========================================
        
        // Disable foreign key checks for truncation
        DB::statement('SET FOREIGN_KEY_CHECKS=0;');

        // Tables to clear
        DB::table('complaint_messages')->truncate();
        DB::table('complaints')->truncate();
        DB::table('order_items')->truncate();
        DB::table('orders')->truncate();
        DB::table('foods')->truncate();
        DB::table('food_categories')->truncate();
        DB::table('restaurants')->truncate();
        DB::table('delivery_partners')->truncate();
        DB::table('wallet_transactions')->truncate();
        DB::table('wallets')->truncate();
        DB::table('addresses')->truncate();
        DB::table('coupons')->truncate();
        DB::table('banners')->truncate();
        
        // Truncate users table to ensure fresh customer and admin records
        DB::table('users')->truncate();

        // Re-enable foreign key checks
        DB::statement('SET FOREIGN_KEY_CHECKS=1;');

        // ==========================================
        // STEP 2: ENSURE ROLES & ADMINS EXIST
        // ==========================================
        $superAdminRole = Role::where('name', 'Super Admin')->first();
        if (!$superAdminRole) {
            $superAdminRole = Role::create([
                'name' => 'Super Admin',
                'description' => 'Full system administrator privileges'
            ]);
        }

        $managerRole = Role::where('name', 'Operations Manager')->first();
        if (!$managerRole) {
            $managerRole = Role::create([
                'name' => 'Operations Manager',
                'description' => 'Manage orders, approvals and drivers'
            ]);
        }

        // Ensure Admin Users exist
        if (!User::where('email', 'admin@fooddash.com')->exists()) {
            User::create([
                'name' => 'Super Admin',
                'email' => 'admin@fooddash.com',
                'phone' => '+91 98765 43210',
                'role' => 'admin',
                'status' => 'active',
                'role_id' => $superAdminRole->id,
                'password' => Hash::make('password'),
            ]);
        }
        if (!User::where('email', 'manager@fooddash.com')->exists()) {
            User::create([
                'name' => 'Operations Manager',
                'email' => 'manager@fooddash.com',
                'phone' => '+91 99999 88888',
                'role' => 'admin',
                'status' => 'active',
                'role_id' => $managerRole->id,
                'password' => Hash::make('password'),
            ]);
        }

        // ==========================================
        // STEP 3: SEED 10 CUSTOMERS
        // ==========================================
        $customersData = [
            ['name' => 'Amit Verma', 'email' => 'amit.verma@gmail.com', 'phone' => '+91 91234 56780', 'avatar' => 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150'],
            ['name' => 'Neha Sharma', 'email' => 'neha.sharma@gmail.com', 'phone' => '+91 98765 12345', 'avatar' => 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150'],
            ['name' => 'Rohan Sen', 'email' => 'rohan.sen@gmail.com', 'phone' => '+91 95432 10987', 'avatar' => 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150'],
            ['name' => 'Priya Patel', 'email' => 'priya.patel@gmail.com', 'phone' => '+91 90123 45678', 'avatar' => 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150'],
            ['name' => 'Sanjay Singh', 'email' => 'sanjay.singh@gmail.com', 'phone' => '+91 96543 21098', 'avatar' => 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150'],
            ['name' => 'Anjali Gupta', 'email' => 'anjali.gupta@gmail.com', 'phone' => '+91 98888 77777', 'avatar' => 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'],
            ['name' => 'Vikram Malhotra', 'email' => 'vikram.m@gmail.com', 'phone' => '+91 97777 66666', 'avatar' => 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150'],
            ['name' => 'Karan Johar', 'email' => 'karan.johar@gmail.com', 'phone' => '+91 96666 55555', 'avatar' => 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=150'],
            ['name' => 'Shalini Rao', 'email' => 'shalini.rao@gmail.com', 'phone' => '+91 95555 44444', 'avatar' => 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150'],
            ['name' => 'Deepak Reddy', 'email' => 'deepak.reddy@gmail.com', 'phone' => '+91 94444 33333', 'avatar' => 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=150'],
        ];

        $customers = [];
        $cities = ['Mumbai', 'Delhi', 'Bangalore', 'Pune', 'Hyderabad'];

        foreach ($customersData as $index => $c) {
            $customer = User::create([
                'name' => $c['name'],
                'email' => $c['email'],
                'phone' => $c['phone'],
                'avatar' => $c['avatar'],
                'role' => 'customer',
                'status' => 'active',
                'password' => Hash::make('password'),
                'created_at' => Carbon::now()->subDays(rand(10, 60))
            ]);
            $customers[] = $customer;

            // Seed Wallet
            $wallet = Wallet::create([
                'user_id' => $customer->id,
                'balance' => rand(100, 2500) + 0.50
            ]);

            // Seed Wallet Transactions
            for ($t = 0; $t < rand(2, 5); $t++) {
                WalletTransaction::create([
                    'wallet_id' => $wallet->id,
                    'amount' => rand(50, 500),
                    'type' => rand(0, 1) ? 'deposit' : 'debit',
                    'description' => rand(0, 1) ? 'Added funds via UPI' : 'Order payment cashback/refund',
                    'created_at' => Carbon::now()->subDays(rand(1, 10))
                ]);
            }

            // Seed 2 Addresses for each customer
            $city = $cities[$index % count($cities)];
            Address::create([
                'user_id' => $customer->id,
                'address_line_1' => 'Flat No ' . rand(101, 1509) . ', Landmark Residency',
                'address_line_2' => 'Main Road, Sector ' . rand(1, 12),
                'city' => $city,
                'latitude' => 19.0760 + (rand(-100, 100) / 10000),
                'longitude' => 72.8777 + (rand(-100, 100) / 10000),
                'type' => 'home'
            ]);
            Address::create([
                'user_id' => $customer->id,
                'address_line_1' => 'Office No ' . rand(201, 808) . ', Tech Hub Park',
                'address_line_2' => 'Business District, Phase ' . rand(1, 3),
                'city' => $city,
                'latitude' => 19.0760 + (rand(-100, 100) / 10000),
                'longitude' => 72.8777 + (rand(-100, 100) / 10000),
                'type' => 'work'
            ]);
        }

        // ==========================================
        // STEP 4: SEED 10 RESTAURANTS
        // ==========================================
        $restaurantsData = [
            ['name' => 'Punjab Grill Cafe', 'cuisine' => 'North Indian', 'logo' => 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=150'],
            ['name' => 'Spicy Burger Joint', 'cuisine' => 'Fast Food', 'logo' => 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=150'],
            ['name' => 'Dragon Wok', 'cuisine' => 'Chinese', 'logo' => 'https://images.unsplash.com/photo-1525755662778-989d0524087e?w=150'],
            ['name' => 'Mama\'s Pizzeria', 'cuisine' => 'Italian', 'logo' => 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=150'],
            ['name' => 'Sushi Master', 'cuisine' => 'Japanese', 'logo' => 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=150'],
            ['name' => 'Vegan Delight', 'cuisine' => 'Healthy Food', 'logo' => 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=150'],
            ['name' => 'Dakshin Express', 'cuisine' => 'South Indian', 'logo' => 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=150'],
            ['name' => 'Sweet Waffles & Shakes', 'cuisine' => 'Desserts', 'logo' => 'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?w=150'],
            ['name' => 'Biryani Darbar', 'cuisine' => 'Mughlai', 'logo' => 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=150'],
            ['name' => 'The Bistro', 'cuisine' => 'Continental', 'logo' => 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=150'],
        ];

        $restaurants = [];
        $owners = ['Vikram Seth', 'Aditya Roy', 'Kenji Sato', 'Kiran Gowda', 'Meera Nair', 'Rajesh Khanna', 'Siddharth Roy', 'Ritu Dalmia', 'Sanjeev Kapoor', 'Vikas Khanna'];

        foreach ($restaurantsData as $index => $r) {
            $city = $cities[$index % count($cities)];
            $restaurant = Restaurant::create([
                'name' => $r['name'],
                'logo' => $r['logo'],
                'cuisine_type' => $r['cuisine'],
                'city' => $city,
                'address' => 'G-Floor, Shop ' . rand(1, 20) . ', Food Plaza, ' . $city,
                'commission_rate' => rand(10, 20),
                'rating' => rand(350, 490) / 100,
                'status' => 'Active',
                'owner_name' => $owners[$index],
                'owner_phone' => '+91 98' . rand(10000, 99999) . ' ' . rand(10000, 99999),
                'owner_email' => strtolower(str_replace(' ', '', $owners[$index])) . '@gmail.com',
                'bank_name' => 'HDFC Bank',
                'bank_account' => '50100' . rand(1000000, 9999999),
                'bank_ifsc' => 'HDFC0000102',
                'fssai_license' => 'FSSAI-' . rand(100000000, 999999999),
                'gst_certificate' => 'GST-' . rand(10, 99) . 'ABCDE' . rand(1000, 9999) . 'F' . rand(1, 9) . 'Z' . rand(1, 9),
                'pan_card' => 'PAN' . rand(100000, 999999),
                'fssai_status' => 'Approved',
                'gst_status' => 'Approved',
                'pan_status' => 'Approved',
                'bank_status' => 'Approved',
                'status_history' => json_encode([
                    ['status' => 'Pending', 'changed_at' => Carbon::now()->subDays(10)->toDateTimeString()],
                    ['status' => 'Active', 'changed_at' => Carbon::now()->subDays(9)->toDateTimeString()]
                ])
            ]);
            $restaurants[] = $restaurant;

            // ==========================================
            // STEP 5 & 6: SEED CATEGORIES AND REAL FOOD ITEMS DYNAMICALLY PER CUISINE
            // ==========================================
            $cuisineFoods = [
                'North Indian' => [
                    ['name' => 'Butter Chicken Masala', 'category' => 'Main Course', 'price' => 320, 'image' => 'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?w=300', 'is_veg' => false],
                    ['name' => 'Dal Makhani Combo', 'category' => 'Main Course', 'price' => 240, 'image' => 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=300', 'is_veg' => true],
                    ['name' => 'Paneer Tikka Platter', 'category' => 'Starters', 'price' => 260, 'image' => 'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=300', 'is_veg' => true],
                    ['name' => 'Garlic Butter Naan', 'category' => 'Breads', 'price' => 60, 'image' => 'https://images.unsplash.com/photo-1601050690597-df056fb4ce78?w=300', 'is_veg' => true],
                    ['name' => 'Veg Seekh Kabab', 'category' => 'Starters', 'price' => 199, 'image' => 'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=300', 'is_veg' => true],
                ],
                'Fast Food' => [
                    ['name' => 'Double Cheese Whopper', 'category' => 'Burgers', 'price' => 189, 'image' => 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300', 'is_veg' => false],
                    ['name' => 'Crispy Aloo Tikki Burger', 'category' => 'Burgers', 'price' => 119, 'image' => 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=300', 'is_veg' => true],
                    ['name' => 'Salted Peri-Peri Fries', 'category' => 'Sides', 'price' => 99, 'image' => 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=300', 'is_veg' => true],
                    ['name' => 'Crispy Chicken Nuggets', 'category' => 'Sides', 'price' => 149, 'image' => 'https://images.unsplash.com/photo-1562967914-608f82629710?w=300', 'is_veg' => false],
                    ['name' => 'Cold Brew Coffee', 'category' => 'Beverages', 'price' => 89, 'image' => 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=300', 'is_veg' => true],
                ],
                'Chinese' => [
                    ['name' => 'Chicken Hakka Noodles', 'category' => 'Main Course', 'price' => 220, 'image' => 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=300', 'is_veg' => false],
                    ['name' => 'Veg Spring Rolls (6 Pcs)', 'category' => 'Starters', 'price' => 140, 'image' => 'https://images.unsplash.com/photo-1544025162-d76694265947?w=300', 'is_veg' => true],
                    ['name' => 'Chilli Paneer Gravy', 'category' => 'Main Course', 'price' => 260, 'image' => 'https://images.unsplash.com/photo-1600891964599-f61ba0e24092?w=300', 'is_veg' => true],
                    ['name' => 'Schezwan Fried Rice', 'category' => 'Main Course', 'price' => 199, 'image' => 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=300', 'is_veg' => true],
                    ['name' => 'Steamed Chicken Momo', 'category' => 'Starters', 'price' => 150, 'image' => 'https://images.unsplash.com/photo-1544025162-d76694265947?w=300', 'is_veg' => false],
                ],
                'Italian' => [
                    ['name' => 'Classic Margherita Pizza', 'category' => 'Pizzas', 'price' => 249, 'image' => 'https://images.unsplash.com/photo-1604068549290-dea0e4a305ca?w=300', 'is_veg' => true],
                    ['name' => 'Double Cheese Pepperoni Pizza', 'category' => 'Pizzas', 'price' => 389, 'image' => 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=300', 'is_veg' => false],
                    ['name' => 'Creamy Alfredo Pasta', 'category' => 'Pasta', 'price' => 279, 'image' => 'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?w=300', 'is_veg' => true],
                    ['name' => 'Garlic Bread Toasties', 'category' => 'Sides', 'price' => 129, 'image' => 'https://images.unsplash.com/photo-1573145959956-6523c9e68656?w=300', 'is_veg' => true],
                ],
                'Japanese' => [
                    ['name' => 'Salmon Sushi roll (8 Pcs)', 'category' => 'Sushi', 'price' => 450, 'image' => 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=300', 'is_veg' => false],
                    ['name' => 'Assorted Veg Tempura', 'category' => 'Starters', 'price' => 220, 'image' => 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=300', 'is_veg' => true],
                    ['name' => 'Spicy Chicken Ramen', 'category' => 'Ramen', 'price' => 389, 'image' => 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=300', 'is_veg' => false],
                ],
                'Healthy Food' => [
                    ['name' => 'Avocado Quinoa Salad', 'category' => 'Salads', 'price' => 220, 'image' => 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=300', 'is_veg' => true],
                    ['name' => 'Protein Bowl', 'category' => 'Bowls', 'price' => 280, 'image' => 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300', 'is_veg' => true],
                    ['name' => 'Seasonal Fruit Salad', 'category' => 'Desserts', 'price' => 160, 'image' => 'https://images.unsplash.com/photo-1519996521430-02b798c1d881?w=300', 'is_veg' => true],
                ],
                'South Indian' => [
                    ['name' => 'Butter Masala Dosa', 'category' => 'Dosa', 'price' => 140, 'image' => 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=300', 'is_veg' => true],
                    ['name' => 'Idli Sambar Combo', 'category' => 'Mains', 'price' => 90, 'image' => 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=300', 'is_veg' => true],
                    ['name' => 'Crispy Medu Vada (2 Pcs)', 'category' => 'Sides', 'price' => 80, 'image' => 'https://images.unsplash.com/photo-1601050690597-df056fb4ce78?w=300', 'is_veg' => true],
                ],
                'Desserts' => [
                    ['name' => 'Double Chocolate Waffle', 'category' => 'Waffles', 'price' => 180, 'image' => 'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?w=300', 'is_veg' => true],
                    ['name' => 'Thick Vanilla Milkshake', 'category' => 'Beverages', 'price' => 120, 'image' => 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=300', 'is_veg' => true],
                    ['name' => 'Warm Choco Lava Cake', 'category' => 'Cakes', 'price' => 110, 'image' => 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=300', 'is_veg' => true],
                ],
                'Mughlai' => [
                    ['name' => 'Chicken Dum Biryani', 'category' => 'Biryani', 'price' => 280, 'image' => 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=300', 'is_veg' => false],
                    ['name' => 'Mutton Biryani Feast', 'category' => 'Biryani', 'price' => 380, 'image' => 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=300', 'is_veg' => false],
                    ['name' => 'Paneer Tikka Biryani', 'category' => 'Biryani', 'price' => 240, 'image' => 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=300', 'is_veg' => true],
                ],
                'Continental' => [
                    ['name' => 'Herb Grilled Chicken Breast', 'category' => 'Mains', 'price' => 350, 'image' => 'https://images.unsplash.com/photo-1532550907401-a500c9a57435?w=300', 'is_veg' => false],
                    ['name' => 'Creamy Caesar Salad', 'category' => 'Salads', 'price' => 220, 'image' => 'https://images.unsplash.com/photo-1550304943-4f24f54ddde9?w=300', 'is_veg' => true],
                    ['name' => 'Classic Garlic Breadsticks', 'category' => 'Sides', 'price' => 140, 'image' => 'https://images.unsplash.com/photo-1573145959956-6523c9e68656?w=300', 'is_veg' => true],
                ]
            ];

            $menuTemplates = $cuisineFoods[$restaurant->cuisine_type] ?? [
                ['name' => $restaurant->name . ' Special Platter', 'category' => 'Mains', 'price' => 299, 'image' => 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300', 'is_veg' => true],
            ];

            $catsMap = [];
            foreach ($menuTemplates as $itemTpl) {
                $catName = $itemTpl['category'];
                if (!isset($catsMap[$catName])) {
                    $catsMap[$catName] = FoodCategory::create([
                        'restaurant_id' => $restaurant->id,
                        'name' => $catName,
                        'description' => 'Fabulous ' . $catName . ' category dishes.'
                    ]);
                }
            }

            foreach ($menuTemplates as $itemTpl) {
                $category = $catsMap[$itemTpl['category']];
                Food::create([
                    'restaurant_id' => $restaurant->id,
                    'food_category_id' => $category->id,
                    'name' => $itemTpl['name'],
                    'description' => 'Delicious recipe made with authentic ingredients and cooked to perfection.',
                    'price' => $itemTpl['price'],
                    'image' => $itemTpl['image'],
                    'is_veg' => $itemTpl['is_veg'],
                    'is_available' => true
                ]);
            }
        }

        // ==========================================
        // STEP 7: SEED 10 DELIVERY PARTNERS
        // ==========================================
        $partnersData = [
            ['name' => 'Rahul Sharma', 'vehicle' => 'bike'],
            ['name' => 'Amit Patel', 'vehicle' => 'scooter'],
            ['name' => 'Suresh Kumar', 'vehicle' => 'cycle'],
            ['name' => 'Vijay Singh', 'vehicle' => 'bike'],
            ['name' => 'Ramesh Yadav', 'vehicle' => 'bike'],
            ['name' => 'Ganesh Rao', 'vehicle' => 'scooter'],
            ['name' => 'Mahesh Verma', 'vehicle' => 'bike'],
            ['name' => 'Sunil Shetty', 'vehicle' => 'scooter'],
            ['name' => 'Jaspreet Singh', 'vehicle' => 'bike'],
            ['name' => 'Vikram Rathore', 'vehicle' => 'bike'],
        ];

        $partners = [];
        foreach ($partnersData as $index => $p) {
            $partner = DeliveryPartner::create([
                'name' => $p['name'],
                'avatar' => 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
                'phone' => '+91 99' . rand(10000, 99999) . ' ' . rand(10000, 99999),
                'email' => strtolower(str_replace(' ', '', $p['name'])) . '@driver.com',
                'vehicle_type' => $p['vehicle'],
                'vehicle_number' => $p['vehicle'] !== 'cycle' ? 'MH-02-' . chr(rand(65, 90)) . chr(rand(65, 90)) . '-' . rand(1000, 9999) : 'N/A',
                'rc_number' => $p['vehicle'] !== 'cycle' ? 'RC-' . rand(1000000, 9999999) : 'N/A',
                'insurance_status' => 'valid',
                'kyc_status' => 'Approved',
                'status' => 'Active',
                'rating' => rand(380, 490) / 100,
                'aadhaar_number' => rand(1000, 9999) . ' ' . rand(1000, 9999) . ' ' . rand(1000, 9999),
                'driving_license' => $p['vehicle'] !== 'cycle' ? 'DL-' . rand(1000000, 9999999) : 'N/A',
                'vehicle_verified' => true,
                'base_pay' => rand(3000, 8000),
                'incentives' => rand(200, 1500),
                'deductions' => rand(0, 300),
                'total_earnings' => rand(5000, 12000),
                'payout_status' => 'processed',
                'aadhaar_status' => 'Approved',
                'license_status' => $p['vehicle'] !== 'cycle' ? 'Approved' : 'N/A',
                'rc_status' => $p['vehicle'] !== 'cycle' ? 'Approved' : 'N/A',
                'insurance_expiry_date' => Carbon::now()->addDays(rand(30, 300))
            ]);
            $partners[] = $partner;
        }

        // ==========================================
        // STEP 8: SEED REALISTIC COUPONS
        // ==========================================
        Coupon::create([
            'code' => 'ZOMATONEW',
            'discount_type' => 'percent',
            'discount_value' => 50.00,
            'min_order_value' => 149.00,
            'max_discount_cap' => 100.00,
            'valid_from' => Carbon::now()->subDays(5),
            'valid_to' => Carbon::now()->addDays(25),
            'usage_limit' => 1000,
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
            'usage_limit' => 500,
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
            'valid_to' => Carbon::now()->subDay(),
            'usage_limit' => 100,
            'usage_count' => 100,
            'is_active' => false
        ]);

        // ==========================================
        // STEP 8.5: SEED 4 BEAUTIFUL BANNERS
        // ==========================================
        \App\Models\Banner::create([
            'title' => 'Margherita Pizza Special',
            'image_url' => 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
            'link_type' => 'restaurant',
            'link_value' => '4',
            'is_active' => true,
            'priority_order' => 1,
            'display_location' => 'home',
            'start_date' => Carbon::now()->subDays(5),
            'end_date' => Carbon::now()->addDays(30)
        ]);
        \App\Models\Banner::create([
            'title' => 'Spicy Chicken Burgers',
            'image_url' => 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
            'link_type' => 'restaurant',
            'link_value' => '2',
            'is_active' => true,
            'priority_order' => 2,
            'display_location' => 'home',
            'start_date' => Carbon::now()->subDays(5),
            'end_date' => Carbon::now()->addDays(30)
        ]);
        \App\Models\Banner::create([
            'title' => 'Biryani Darbar Feast',
            'image_url' => 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800',
            'link_type' => 'restaurant',
            'link_value' => '9',
            'is_active' => true,
            'priority_order' => 3,
            'display_location' => 'home',
            'start_date' => Carbon::now()->subDays(5),
            'end_date' => Carbon::now()->addDays(30)
        ]);
        \App\Models\Banner::create([
            'title' => 'Chicken Noodles Deal',
            'image_url' => 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=800',
            'link_type' => 'restaurant',
            'link_value' => '3',
            'is_active' => true,
            'priority_order' => 4,
            'display_location' => 'home',
            'start_date' => Carbon::now()->subDays(5),
            'end_date' => Carbon::now()->addDays(30)
        ]);

        // ==========================================
        // STEP 9: SEED 5-10 ORDERS PER CUSTOMER (distributed)
        // ==========================================
        $orderIndex = 0;
        $orderStatuses = ['Delivered', 'Delivered', 'Delivered', 'Cancelled', 'Delivered', 'Delivered', 'Preparing', 'On the way', 'Ready', 'Pending'];
        $etOptions = ['20 mins', '25 mins', '30 mins', '35 mins', '40 mins'];

        foreach ($customers as $c) {
            $numOrders = rand(5, 10);
            for ($o = 0; $o < $numOrders; $o++) {
                $orderIndex++;
                $restaurant = $restaurants[rand(0, 9)];
                $partner = $partners[rand(0, 9)];
                $status = $orderStatuses[rand(0, count($orderStatuses) - 1)];

                $foodItems = Food::where('restaurant_id', $restaurant->id)->take(3)->get();
                $amount = 0;
                foreach ($foodItems as $item) {
                    $amount += $item->price * rand(1, 2);
                }
                // Add delivery fee
                $amount += 30.00;

                $orderDate = Carbon::now()->subDays(rand(0, 30))->subHours(rand(0, 23))->subMinutes(rand(0, 59));

                $refundStatus = 'None';
                $refundAmount = 0.00;
                $refundReason = null;
                if ($status === 'Cancelled' && rand(1, 2) === 1) {
                    $refundStatus = rand(0, 1) ? 'Approved' : 'Pending';
                    $refundAmount = $amount;
                    $refundReason = 'Delayed too long / Incorrect address details';
                }

                $order = Order::create([
                    'order_code' => 'ORD-' . (100000 + $orderIndex),
                    'customer_id' => $c->id,
                    'restaurant_id' => $restaurant->id,
                    'delivery_partner_id' => $partner->id,
                    'customer_name' => $c->name,
                    'restaurant_name' => $restaurant->name,
                    'delivery_partner_name' => $partner->name,
                    'amount' => $amount,
                    'status' => $status,
                    'eta' => $etOptions[rand(0, 4)],
                    'estimated_delivery_time' => 30,
                    'actual_delivery_time' => $status === 'Delivered' ? rand(20, 35) : 0,
                    'refund_status' => $refundStatus,
                    'refund_reason' => $refundReason,
                    'refund_amount' => $refundAmount,
                    'complaint_status' => 'None',
                    'complaint_text' => null,
                    'city' => $restaurant->city,
                    'latitude' => 19.0760 + (rand(-100, 100) / 10000),
                    'longitude' => 72.8777 + (rand(-100, 100) / 10000),
                    'created_at' => $orderDate,
                    'updated_at' => $orderDate
                ]);

                // Create Order Items
                foreach ($foodItems as $item) {
                    OrderItem::create([
                        'order_id' => $order->id,
                        'food_id' => $item->id,
                        'name' => $item->name,
                        'quantity' => rand(1, 2),
                        'price' => $item->price
                    ]);
                }

                // Generate complaints for 10% of orders
                if (rand(1, 10) === 1) {
                    $complaintId = DB::table('complaints')->insertGetId([
                        'order_id' => $order->id,
                        'customer_name' => $c->name,
                        'subject' => 'Issue with delivery / Food quality',
                        'description' => 'The food was cold and spilled inside the bag. Requesting refund.',
                        'priority' => rand(0, 1) ? 'high' : 'medium',
                        'status' => rand(0, 1) ? 'resolved' : 'pending',
                        'created_at' => $orderDate->addMinutes(40),
                        'updated_at' => $orderDate->addMinutes(40),
                    ]);

                    DB::table('complaint_messages')->insert([
                        'complaint_id' => $complaintId,
                        'sender' => 'customer',
                        'message' => 'The packaging was torn completely.',
                        'created_at' => $orderDate->addMinutes(45),
                        'updated_at' => $orderDate->addMinutes(45),
                    ]);
                }
            }
        }

        // ==========================================
        // STEP 10: SEED NOTIFICATIONS
        // ==========================================
        Notification::create([
            'title' => 'Monsoon Season Special Offers!',
            'message' => 'Enjoy 30% off from top-rated restaurants during rain hours today!',
            'target_audience' => 'all_customers',
            'status' => 'sent',
            'sent_count' => 10,
            'created_by' => 'Super Admin'
        ]);

        Notification::create([
            'title' => 'Weekly Performance Incentives',
            'message' => 'Complete 30 deliveries this week to earn an extra 1,500 rupees.',
            'target_audience' => 'all_delivery_partners',
            'status' => 'sent',
            'sent_count' => 10,
            'created_by' => 'Super Admin'
        ]);

        // ==========================================
        // STEP 11: SEED ACTIVITY LOGS
        // ==========================================
        ActivityLog::create([
            'user_id' => 1,
            'user_name' => 'Super Admin',
            'action' => 'Login',
            'description' => 'Super Admin logged in successfully',
            'ip_address' => '127.0.0.1'
        ]);

        ActivityLog::create([
            'user_id' => 1,
            'user_name' => 'Super Admin',
            'action' => 'Database Seeding',
            'description' => 'Relational demo data seeded successfully',
            'ip_address' => '127.0.0.1'
        ]);
    }
}
