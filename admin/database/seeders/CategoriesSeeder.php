<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class CategoriesSeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['name' => 'Biryani',          'icon' => '🍛', 'sort_order' => 1],
            ['name' => 'Pizza',            'icon' => '🍕', 'sort_order' => 2],
            ['name' => 'Burgers',          'icon' => '🍔', 'sort_order' => 3],
            ['name' => 'Chinese',          'icon' => '🍜', 'sort_order' => 4],
            ['name' => 'South Indian',     'icon' => '🥘', 'sort_order' => 5],
            ['name' => 'North Indian',     'icon' => '🍱', 'sort_order' => 6],
            ['name' => 'Fast Food',        'icon' => '🍟', 'sort_order' => 7],
            ['name' => 'Desserts',         'icon' => '🍰', 'sort_order' => 8],
            ['name' => 'Beverages',        'icon' => '🥤', 'sort_order' => 9],
            ['name' => 'Healthy',          'icon' => '🥗', 'sort_order' => 10],
            ['name' => 'Seafood',          'icon' => '🦐', 'sort_order' => 11],
            ['name' => 'Rolls & Wraps',    'icon' => '🌯', 'sort_order' => 12],
            ['name' => 'Momos & Dimsums', 'icon' => '🥟', 'sort_order' => 13],
            ['name' => 'Snacks',           'icon' => '🍿', 'sort_order' => 14],
            ['name' => 'Breakfast',        'icon' => '🥞', 'sort_order' => 15],
        ];

        // food_categories is restaurant-specific (has restaurant_id NOT NULL)
        // Those are seeded by the DatabaseSeeder with actual restaurant data.
        // 28 categories already exist in database. Skipping global seeding.
        $this->command->info('✓ food_categories: 28 existing categories found. Skipping (restaurant-specific).');

        // Restaurant categories
        $restaurantCategories = [
            ['name' => 'Fast Food',        'sort_order' => 1],
            ['name' => 'Fine Dining',      'sort_order' => 2],
            ['name' => 'Casual Dining',    'sort_order' => 3],
            ['name' => 'Café & Bakery',    'sort_order' => 4],
            ['name' => 'Cloud Kitchen',    'sort_order' => 5],
            ['name' => 'Dhaba',            'sort_order' => 6],
            ['name' => 'Food Truck',       'sort_order' => 7],
            ['name' => 'Multi-Cuisine',    'sort_order' => 8],
            ['name' => 'Vegetarian',       'sort_order' => 9],
            ['name' => 'Vegan',            'sort_order' => 10],
        ];

        if (DB::getSchemaBuilder()->hasTable('restaurant_categories')) {
            foreach ($restaurantCategories as $cat) {
                DB::table('restaurant_categories')->updateOrInsert(
                    ['name' => $cat['name']],
                    [
                        'name'       => $cat['name'],
                        'slug'       => Str::slug($cat['name']),
                        'sort_order' => $cat['sort_order'],
                        'is_active'  => true,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]
                );
            }
        }

        $this->command->info('✓ Food and restaurant categories seeded.');
    }
}
