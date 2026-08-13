<?php
// One-time script: activate all admins and ensure correct hashed passwords

chdir(__DIR__);
require_once 'vendor/autoload.php';

$app = require_once 'bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

// 1. Activate all existing admins
$updated = DB::table('admins')->update([
    'status'         => 'active',
    'login_attempts' => 0,
    'locked_until'   => null,
]);
echo "Updated $updated admin(s) to active status.\n";

// 2. Show all admins
$admins = DB::table('admins')->select('id', 'name', 'email', 'role', 'status', 'password')->get();
foreach ($admins as $admin) {
    echo "  ID={$admin->id} | {$admin->email} | {$admin->role} | {$admin->status}\n";
}

// 3. Verify password hash for admin@fooddash.com
$admin = DB::table('admins')->where('email', 'admin@fooddash.com')->first();
if ($admin) {
    $ok = Hash::check('password', $admin->password);
    echo "Password check for admin@fooddash.com: " . ($ok ? "OK" : "FAILED - fixing...") . "\n";
    if (!$ok) {
        DB::table('admins')->where('id', $admin->id)->update(['password' => Hash::make('password')]);
        echo "  Password reset to 'password'\n";
    }
} else {
    echo "admin@fooddash.com not found — creating...\n";
    DB::table('admins')->insert([
        'name'       => 'Super Admin',
        'email'      => 'admin@fooddash.com',
        'password'   => Hash::make('password'),
        'role'       => 'super_admin',
        'status'     => 'active',
        'created_at' => now(),
        'updated_at' => now(),
    ]);
    echo "  Created admin@fooddash.com / password\n";
}

// 4. Also verify admin@fooddelivery.com
$admin2 = DB::table('admins')->where('email', 'admin@fooddelivery.com')->first();
if ($admin2) {
    $ok2 = Hash::check('Admin@123', $admin2->password);
    echo "Password check for admin@fooddelivery.com: " . ($ok2 ? "OK" : "FAILED - fixing...") . "\n";
    if (!$ok2) {
        DB::table('admins')->where('id', $admin2->id)->update(['password' => Hash::make('Admin@123')]);
        echo "  Password reset to 'Admin@123'\n";
    }
} else {
    echo "admin@fooddelivery.com not found — creating...\n";
    DB::table('admins')->insert([
        'name'       => 'Food Delivery Admin',
        'email'      => 'admin@fooddelivery.com',
        'password'   => Hash::make('Admin@123'),
        'role'       => 'super_admin',
        'status'     => 'active',
        'created_at' => now(),
        'updated_at' => now(),
    ]);
    echo "  Created admin@fooddelivery.com / Admin@123\n";
}

echo "\nDone. All admins are active and passwords verified.\n";
