<?php

// Bootstrap Laravel inside the script using absolute paths
require_once 'c:/xampp/htdocs/Zomato 2/admin/vendor/autoload.php';
$app = require_once 'c:/xampp/htdocs/Zomato 2/admin/bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use App\Models\Admin;
use Illuminate\Support\Facades\Hash;

// Delete any existing admin with this email to avoid duplicates
Admin::where('email', 'admin@fooddelivery.com')->delete();

$admin = Admin::create([
    'name' => 'Super Admin',
    'email' => 'admin@fooddelivery.com',
    'password' => Hash::make('Admin@123'),
    'role' => 'super_admin'
]);

echo "Admin account created — email: admin@fooddelivery.com / password: Admin@123\n";
