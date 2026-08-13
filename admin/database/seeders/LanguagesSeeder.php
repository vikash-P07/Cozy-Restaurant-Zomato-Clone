<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class LanguagesSeeder extends Seeder
{
    public function run(): void
    {
        $languages = [
            ['name' => 'English',    'code' => 'en', 'is_rtl' => false, 'is_default' => true,  'is_active' => true],
            ['name' => 'Hindi',      'code' => 'hi', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
            ['name' => 'Arabic',     'code' => 'ar', 'is_rtl' => true,  'is_default' => false, 'is_active' => true],
            ['name' => 'Tamil',      'code' => 'ta', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
            ['name' => 'Telugu',     'code' => 'te', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
            ['name' => 'Kannada',    'code' => 'kn', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
            ['name' => 'Malayalam',  'code' => 'ml', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
            ['name' => 'Bengali',    'code' => 'bn', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
            ['name' => 'Marathi',    'code' => 'mr', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
            ['name' => 'Gujarati',   'code' => 'gu', 'is_rtl' => false, 'is_default' => false, 'is_active' => true],
        ];

        foreach ($languages as $lang) {
            DB::table('languages')->updateOrInsert(
                ['code' => $lang['code']],
                array_merge($lang, ['created_at' => now(), 'updated_at' => now()])
            );
        }

        $this->command->info('✓ Languages seeded.');
    }
}
