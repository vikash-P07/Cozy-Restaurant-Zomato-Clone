<?php

// Boot Laravel
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\User;
use App\Models\DeliveryPartner;
use Illuminate\Support\Facades\Hash;

echo "Syncing delivery partners to users table...\n";

$partners = DeliveryPartner::all();
foreach ($partners as $partner) {
    // Check if user already exists
    $userExists = User::where('phone', $partner->phone)->orWhere('email', $partner->email)->first();
    if (!$userExists) {
        $user = User::create([
            'name' => $partner->name,
            'email' => $partner->email,
            'phone' => $partner->phone,
            'role' => 'delivery',
            'status' => 'active',
            'password' => Hash::make('password'),
        ]);
        echo "Created user for partner: {$partner->name} (Role: delivery)\n";
    } else {
        // Ensure role is delivery
        if ($userExists->role !== 'delivery') {
            $userExists->role = 'delivery';
            $userExists->save();
            echo "Updated role to delivery for existing user: {$partner->name}\n";
        } else {
            echo "Partner user already exists and matches: {$partner->name}\n";
        }
    }
}

echo "Sync completed!\n";
