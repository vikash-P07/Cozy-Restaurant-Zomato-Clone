<?php

// Boot Laravel
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\RestaurantUser;
use Illuminate\Support\Facades\Hash;

echo "Syncing restaurant users to database...\n";

$users = [
    [
        'restaurant_id' => 1,
        'name' => 'Vikram Sethii',
        'email' => 'punjab@cozi.com',
        'password' => Hash::make('password'),
        'phone' => '9876543211',
        'status' => 'Active'
    ],
    [
        'restaurant_id' => 3,
        'name' => 'Burger Joint Owner',
        'email' => 'burger@cozi.com',
        'password' => Hash::make('password'),
        'phone' => '9876543212',
        'status' => 'Active'
    ],
    [
        'restaurant_id' => 4,
        'name' => 'Mama Pizzeria Owner',
        'email' => 'pizza@cozi.com',
        'password' => Hash::make('password'),
        'phone' => '9876543214',
        'status' => 'Active'
    ]
];

foreach ($users as $u) {
    $exists = RestaurantUser::where('email', $u['email'])->first();
    if (!$exists) {
        RestaurantUser::create($u);
        echo "Created restaurant user: {$u['email']}\n";
    } else {
        echo "Restaurant user already exists: {$u['email']}\n";
    }
}

echo "Sync completed!\n";
