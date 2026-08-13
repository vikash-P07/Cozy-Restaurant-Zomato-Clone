<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        try {
            Schema::table('restaurants', function (Blueprint $table) {
                $table->index('status');
                $table->index('city');
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('foods', function (Blueprint $table) {
                $table->index('restaurant_id');
                $table->index('food_category_id');
                $table->index('is_available');
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('orders', function (Blueprint $table) {
                $table->index('restaurant_id');
                $table->index('customer_id');
                $table->index('status');
                $table->index('city');
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('order_items', function (Blueprint $table) {
                $table->index('food_id');
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('addresses', function (Blueprint $table) {
                $table->index('user_id');
                $table->index('city');
                $table->index(['latitude', 'longitude']);
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('banners', function (Blueprint $table) {
                $table->index('display_location');
                $table->index('is_active');
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('food_categories', function (Blueprint $table) {
                $table->index('restaurant_id');
            });
        } catch (\Exception $e) {}
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        try {
            Schema::table('restaurants', function (Blueprint $table) {
                $table->dropIndex(['status']);
                $table->dropIndex(['city']);
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('foods', function (Blueprint $table) {
                $table->dropIndex(['restaurant_id']);
                $table->dropIndex(['food_category_id']);
                $table->dropIndex(['is_available']);
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('orders', function (Blueprint $table) {
                $table->dropIndex(['restaurant_id']);
                $table->dropIndex(['customer_id']);
                $table->dropIndex(['status']);
                $table->dropIndex(['city']);
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('order_items', function (Blueprint $table) {
                $table->dropIndex(['food_id']);
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('addresses', function (Blueprint $table) {
                $table->dropIndex(['user_id']);
                $table->dropIndex(['city']);
                $table->dropIndex(['latitude', 'longitude']);
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('banners', function (Blueprint $table) {
                $table->dropIndex(['display_location']);
                $table->dropIndex(['is_active']);
            });
        } catch (\Exception $e) {}

        try {
            Schema::table('food_categories', function (Blueprint $table) {
                $table->dropIndex(['restaurant_id']);
            });
        } catch (\Exception $e) {}
    }
};
