<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AppSettingsSeeder extends Seeder
{
    public function run(): void
    {
        $settings = [
            // --- General ---
            ['key' => 'app_name',                   'value' => 'COZY Delivery',       'group' => 'general',  'description' => 'Application display name'],
            ['key' => 'app_version',                'value' => '1.0.0',               'group' => 'general',  'description' => 'Current app version'],
            ['key' => 'min_android_version',        'value' => '1.0.0',               'group' => 'general',  'description' => 'Minimum Android app version'],
            ['key' => 'min_ios_version',            'value' => '1.0.0',               'group' => 'general',  'description' => 'Minimum iOS app version'],
            ['key' => 'latest_android_version',     'value' => '1.0.0',               'group' => 'general',  'description' => 'Latest Android app version'],
            ['key' => 'latest_ios_version',         'value' => '1.0.0',               'group' => 'general',  'description' => 'Latest iOS app version'],
            ['key' => 'force_update',               'value' => '0',                   'group' => 'general',  'description' => 'Force update flag (0=no, 1=yes)'],
            ['key' => 'maintenance_mode',           'value' => '0',                   'group' => 'general',  'description' => 'Maintenance mode flag'],
            ['key' => 'support_email',              'value' => 'support@COZY.in',     'group' => 'general',  'description' => 'Support email address'],
            ['key' => 'support_phone',              'value' => '+91-9999999999',       'group' => 'general',  'description' => 'Support phone number'],
            ['key' => 'default_currency',           'value' => 'INR',                 'group' => 'general',  'description' => 'Default currency code'],
            ['key' => 'default_language',           'value' => 'en',                  'group' => 'general',  'description' => 'Default language code'],
            // --- Orders ---
            ['key' => 'min_order_amount',           'value' => '100',                 'group' => 'orders',   'description' => 'Minimum order value (INR)'],
            ['key' => 'max_order_amount',           'value' => '10000',               'group' => 'orders',   'description' => 'Maximum order value (INR)'],
            ['key' => 'free_delivery_threshold',    'value' => '500',                 'group' => 'orders',   'description' => 'Order amount for free delivery (INR)'],
            ['key' => 'order_auto_cancel_minutes',  'value' => '15',                  'group' => 'orders',   'description' => 'Auto-cancel unaccepted orders after X minutes'],
            // --- Delivery ---
            ['key' => 'base_delivery_fee',          'value' => '30',                  'group' => 'delivery', 'description' => 'Base delivery fee (INR)'],
            ['key' => 'per_km_delivery_fee',        'value' => '5',                   'group' => 'delivery', 'description' => 'Per km delivery charge (INR)'],
            ['key' => 'max_delivery_radius_km',     'value' => '10',                  'group' => 'delivery', 'description' => 'Maximum delivery radius in km'],
            ['key' => 'rider_assignment_timeout',   'value' => '60',                  'group' => 'delivery', 'description' => 'Seconds to accept before reassigning'],
            ['key' => 'max_rider_attempts',         'value' => '3',                   'group' => 'delivery', 'description' => 'Max riders to try before cancelling'],
            // --- Commission ---
            ['key' => 'restaurant_commission_pct',  'value' => '20',                  'group' => 'commission','description' => 'Platform commission from restaurants (%)'],
            ['key' => 'rider_base_earnings',        'value' => '40',                  'group' => 'commission','description' => 'Rider base earning per delivery (INR)'],
            ['key' => 'gst_rate',                   'value' => '5',                   'group' => 'commission','description' => 'GST rate applied to platform commission (%)'],
            ['key' => 'payment_gateway_fee_pct',    'value' => '2',                   'group' => 'commission','description' => 'Payment gateway fee (%)'],
            // --- Wallet ---
            ['key' => 'wallet_min_topup',           'value' => '100',                 'group' => 'wallet',   'description' => 'Minimum wallet top-up amount (INR)'],
            ['key' => 'wallet_max_topup',           'value' => '50000',               'group' => 'wallet',   'description' => 'Maximum wallet top-up amount (INR)'],
            ['key' => 'wallet_min_withdraw',        'value' => '200',                 'group' => 'wallet',   'description' => 'Minimum withdrawal amount (INR)'],
            ['key' => 'referral_bonus_referee',     'value' => '50',                  'group' => 'wallet',   'description' => 'Bonus for referee (person who joined)'],
            ['key' => 'referral_bonus_referrer',    'value' => '25',                  'group' => 'wallet',   'description' => 'Bonus for referrer (person who invited)'],
            // --- OTP ---
            ['key' => 'otp_length',                 'value' => '6',                   'group' => 'auth',     'description' => 'OTP code length'],
            ['key' => 'otp_expiry_minutes',         'value' => '10',                  'group' => 'auth',     'description' => 'OTP expiry in minutes'],
            ['key' => 'otp_max_attempts',           'value' => '5',                   'group' => 'auth',     'description' => 'Max failed OTP attempts before lockout'],
        ];

        foreach ($settings as $setting) {
            DB::table('app_settings')->updateOrInsert(
                ['key' => $setting['key']],
                array_merge($setting, ['created_at' => now(), 'updated_at' => now()])
            );
        }

        $this->command->info('✓ App settings seeded (' . count($settings) . ' keys).');
    }
}
