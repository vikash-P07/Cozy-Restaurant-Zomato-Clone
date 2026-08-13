<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class TestRiderSeeder extends Seeder
{
    public function run(): void
    {
        // Create user with delivery role
        $userId = DB::table('users')->insertGetId([
            'name'              => 'Test Rider',
            'email'             => 'rider@test.com',
            'phone'             => '9999999999',
            'password'          => Hash::make('password123'),
            'role'              => 'delivery',
            'email_verified_at' => now(),
            'created_at'        => now(),
            'updated_at'        => now(),
        ]);

        // Update first delivery_partner to use this email (for KYC link)
        DB::table('delivery_partners')
            ->where('id', 1)
            ->update(['email' => 'rider@test.com']);

        echo "✅ Test rider created!\n";
        echo "📧 Email: rider@test.com\n";
        echo "🔑 Password: password123\n";
        echo "👤 User ID: {$userId}\n";
    }
}
