<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('sub_categories')) {
            Schema::create('sub_categories', function (Blueprint $table) {
                $table->id();
                $table->foreignId('category_id')->constrained('food_categories')->cascadeOnDelete();
                $table->foreignId('restaurant_id')->nullable()->constrained('restaurants')->cascadeOnDelete();
                $table->string('name');
                $table->string('slug')->unique();
                $table->string('image')->nullable();
                $table->text('description')->nullable();
                $table->integer('sort_order')->default(0);
                $table->boolean('is_active')->default(true);
                $table->timestamps();
                $table->softDeletes();

                $table->index('category_id');
                $table->index('restaurant_id');
                $table->index('is_active');
            });
        }

        if (!Schema::hasTable('food_attributes')) {
            Schema::create('food_attributes', function (Blueprint $table) {
                $table->id();
                $table->foreignId('food_id')->constrained('foods')->cascadeOnDelete();
                $table->string('attribute_key', 100);
                $table->string('attribute_value', 255);
                $table->string('attribute_group', 100)->nullable();
                $table->integer('sort_order')->default(0);
                $table->timestamps();

                $table->index('food_id');
                $table->index(['food_id', 'attribute_key']);
            });
        }

        if (!Schema::hasTable('food_inventory')) {
            Schema::create('food_inventory', function (Blueprint $table) {
                $table->id();
                $table->foreignId('food_id')->constrained('foods')->cascadeOnDelete();
                $table->foreignId('restaurant_id')->constrained('restaurants')->cascadeOnDelete();
                $table->integer('stock_count')->default(0);
                $table->integer('low_stock_threshold')->default(5);
                $table->boolean('track_inventory')->default(false);
                $table->boolean('is_available')->default(true);
                $table->timestamp('available_from')->nullable();
                $table->timestamp('available_until')->nullable();
                $table->string('sku', 100)->nullable();
                $table->timestamps();

                $table->unique(['food_id', 'restaurant_id']);
                $table->index('food_id');
                $table->index('restaurant_id');
                $table->index('is_available');
            });
        }

        if (!Schema::hasTable('food_reviews')) {
            Schema::create('food_reviews', function (Blueprint $table) {
                $table->id();
                $table->foreignId('food_id')->constrained('foods')->cascadeOnDelete();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->tinyInteger('rating')->unsigned();
                $table->text('comment')->nullable();
                $table->json('media_urls')->nullable();
                $table->boolean('is_verified_purchase')->default(true);
                $table->boolean('is_published')->default(true);
                $table->timestamps();
                $table->softDeletes();

                $table->unique(['food_id', 'user_id', 'order_id']);
                $table->index('food_id');
                $table->index('user_id');
                $table->index('rating');
                $table->index('is_published');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('food_reviews');
        Schema::dropIfExists('food_inventory');
        Schema::dropIfExists('food_attributes');
        Schema::dropIfExists('sub_categories');
    }
};
