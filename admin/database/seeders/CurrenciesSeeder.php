<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class CurrenciesSeeder extends Seeder
{
    public function run(): void
    {
        $currencies = [
            ['name' => 'Indian Rupee',      'code' => 'INR', 'symbol' => '₹',  'symbol_position' => 'before', 'exchange_rate' => 1.000000,  'is_default' => true,  'is_active' => true],
            ['name' => 'US Dollar',         'code' => 'USD', 'symbol' => '$',  'symbol_position' => 'before', 'exchange_rate' => 0.012000,  'is_default' => false, 'is_active' => true],
            ['name' => 'UAE Dirham',        'code' => 'AED', 'symbol' => 'د.إ','symbol_position' => 'before', 'exchange_rate' => 0.044000,  'is_default' => false, 'is_active' => true],
            ['name' => 'British Pound',     'code' => 'GBP', 'symbol' => '£',  'symbol_position' => 'before', 'exchange_rate' => 0.0095000, 'is_default' => false, 'is_active' => true],
            ['name' => 'Euro',              'code' => 'EUR', 'symbol' => '€',  'symbol_position' => 'before', 'exchange_rate' => 0.011000,  'is_default' => false, 'is_active' => true],
            ['name' => 'Saudi Riyal',       'code' => 'SAR', 'symbol' => '﷼',  'symbol_position' => 'before', 'exchange_rate' => 0.045000,  'is_default' => false, 'is_active' => true],
        ];

        foreach ($currencies as $currency) {
            DB::table('currencies')->updateOrInsert(
                ['code' => $currency['code']],
                array_merge($currency, ['rate_updated_at' => now(), 'created_at' => now(), 'updated_at' => now()])
            );
        }

        $this->command->info('✓ Currencies seeded.');
    }
}
