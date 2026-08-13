<?php

// Bootstrap Laravel inside the script using absolute paths
require_once 'c:/xampp/htdocs/Zomato 2/admin/vendor/autoload.php';
$app = require_once 'c:/xampp/htdocs/Zomato 2/admin/bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use App\Models\Admin;
use Illuminate\Support\Facades\Hash;

// Add admin@fooddash.com to new admins table
Admin::updateOrCreate(
    ['email' => 'admin@fooddash.com'],
    [
        'name' => 'Super Admin',
        'password' => Hash::make('password'),
        'role' => 'super_admin'
    ]
);

// Add manager@fooddash.com to new admins table
Admin::updateOrCreate(
    ['email' => 'manager@fooddash.com'],
    [
        'name' => 'Operations Manager',
        'password' => Hash::make('password'),
        'role' => 'operations_manager'
    ]
);

echo "Old Admin credentials successfully connected and seeded into the admins table!\n";
