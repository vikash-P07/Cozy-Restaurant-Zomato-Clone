<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Order;
use App\Models\FoodCategory;
use App\Models\Food;
use App\Models\Review;
use App\Models\Notification;
use App\Models\Wallet;

$admin = User::where('email', 'admin@cozy.com')->first();
$customer = User::where('email', 'customer@cozy.com')->first();
$restaurant = Restaurant::first();
$rider = DeliveryPartner::first();

echo "Admin ID: " . ($admin ? $admin->id : 1) . "\n";
echo "Customer ID: " . ($customer ? $customer->id : 2) . "\n";
echo "Restaurant ID: " . ($restaurant ? $restaurant->id : 1) . "\n";
echo "Rider ID: " . ($rider ? $rider->id : 1) . "\n";
echo "Categories Count: " . FoodCategory::count() . "\n";
echo "Food Count: " . Food::count() . "\n";
echo "Orders Count: " . Order::count() . "\n";
echo "Reviews Count: " . Review::count() . "\n";
echo "Notifications Count: " . Notification::count() . "\n";
echo "Wallets Count: " . Wallet::count() . "\n";
echo "Order IDs: " . implode(', ', Order::pluck('id')->toArray()) . "\n";
