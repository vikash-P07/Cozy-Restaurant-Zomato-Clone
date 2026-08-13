<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('offers')) {
            Schema::create('offers', function (Blueprint $table) {
                $table->id();
                $table->string('title');
                $table->string('slug')->unique();
                $table->text('description')->nullable();
                $table->string('image')->nullable();
                $table->enum('offer_type', ['flat_discount','percentage_discount','free_delivery','buy_one_get_one','combo','flash_sale']);
                $table->decimal('discount_value', 10, 2)->default(0);
                $table->decimal('min_order_amount', 10, 2)->default(0);
                $table->decimal('max_discount_cap', 10, 2)->nullable();
                $table->foreignId('restaurant_id')->nullable()->constrained('restaurants')->cascadeOnDelete();
                $table->foreignId('food_id')->nullable()->constrained('foods')->cascadeOnDelete();
                $table->foreignId('category_id')->nullable()->constrained('food_categories')->cascadeOnDelete();
                $table->boolean('is_active')->default(true);
                $table->boolean('is_featured')->default(false);
                $table->integer('max_redemptions')->nullable();
                $table->integer('current_redemptions')->default(0);
                $table->timestamp('starts_at')->nullable();
                $table->timestamp('ends_at')->nullable();
                $table->timestamps();
                $table->softDeletes();

                $table->index('restaurant_id');
                $table->index('is_active');
                $table->index('offer_type');
                $table->index(['starts_at', 'ends_at']);
            });
        }

        if (!Schema::hasTable('coupon_usages')) {
            Schema::create('coupon_usages', function (Blueprint $table) {
                $table->id();
                $table->foreignId('coupon_id')->constrained('coupons')->cascadeOnDelete();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->string('coupon_code', 50);
                $table->decimal('discount_applied', 10, 2);
                $table->timestamp('used_at')->useCurrent();
                $table->timestamps();

                $table->unique(['coupon_id', 'user_id', 'order_id']);
                $table->index('coupon_id');
                $table->index('user_id');
                $table->index('order_id');
                $table->index('coupon_code');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('coupon_usages');
        Schema::dropIfExists('offers');
    }
};
