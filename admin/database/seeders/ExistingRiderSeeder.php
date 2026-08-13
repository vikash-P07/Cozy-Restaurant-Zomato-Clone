<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class ExistingRiderSeeder extends Seeder
{
    public function run(): void
    {
        // Link user accounts to existing delivery_partners (Approved, Active)
        $riders = [
            ['email' => 'amitpatel@driver.com',    'name' => 'Amit Patel',     'phone' => '9111111111'],
            ['email' => 'sureshkumar@driver.com',  'name' => 'Suresh Kumar',   'phone' => '9222222222'],
            ['email' => 'vijaysingh@driver.com',   'name' => 'Vijay Singh',    'phone' => '9333333333'],
        ];

        foreach ($riders as $rider) {
            $exists = DB::table('users')->where('email', $rider['email'])->exists();
            if (!$exists) {
                DB::table('users')->insert([
                    'name'              => $rider['name'],
                    'email'             => $rider['email'],
                    'phone'             => $rider['phone'],
                    'password'          => Hash::make('delivery123'),
                    'role'              => 'delivery',
                    'status'            => 'active',
                    'email_verified_at' => now(),
                    'created_at'        => now(),
                    'updated_at'        => now(),
                ]);
                echo "✅ Created: {$rider['email']}\n";
            } else {
                echo "⏭️  Already exists: {$rider['email']}\n";
            }
        }

        echo "\n🔑 Password for all: delivery123\n";
    }
}
