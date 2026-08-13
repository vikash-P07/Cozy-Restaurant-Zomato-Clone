<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // -------------------------------------------------------
        // customers — Extended profile beyond the users table
        // -------------------------------------------------------
        if (!Schema::hasTable('customers')) {
            Schema::create('customers', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->string('avatar')->nullable();
                $table->date('date_of_birth')->nullable();
                $table->enum('gender', ['male', 'female', 'other'])->nullable();
                $table->string('referral_code', 20)->unique()->nullable();
                $table->string('referred_by', 20)->nullable();
                $table->enum('loyalty_tier', ['bronze', 'silver', 'gold', 'platinum'])->default('bronze');
                $table->integer('loyalty_points')->default(0);
                $table->boolean('is_verified')->default(false);
                $table->boolean('is_active')->default(true);
                $table->boolean('marketing_opt_in')->default(true);
                $table->string('preferred_language', 10)->default('en');
                $table->string('preferred_currency', 10)->default('INR');
                $table->json('preferences')->nullable()->comment('dietary, cuisine preferences');
                $table->decimal('total_spent', 12, 2)->default(0);
                $table->integer('total_orders')->default(0);
                $table->timestamp('last_order_at')->nullable();
                $table->timestamps();
                $table->softDeletes();

                $table->index('user_id');
                $table->index('referral_code');
                $table->index('loyalty_tier');
                $table->index('is_active');
            });
        }

        // -------------------------------------------------------
        // customer_favorites — Polymorphic favourites
        // -------------------------------------------------------
        if (!Schema::hasTable('customer_favorites')) {
            Schema::create('customer_favorites', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->morphs('favorable'); // favorable_type, favorable_id (Restaurant / Food)
                $table->timestamps();

                $table->unique(['user_id', 'favorable_type', 'favorable_id'], 'uf_unique');
                $table->index('user_id');
            });
        }

        // -------------------------------------------------------
        // customer_coupons — Coupons assigned to specific customers
        // -------------------------------------------------------
        if (!Schema::hasTable('customer_coupons')) {
            Schema::create('customer_coupons', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->foreignId('coupon_id')->constrained('coupons')->cascadeOnDelete();
                $table->boolean('is_used')->default(false);
                $table->timestamp('used_at')->nullable();
                $table->timestamp('expires_at')->nullable();
                $table->timestamps();

                $table->unique(['user_id', 'coupon_id']);
                $table->index('user_id');
                $table->index('coupon_id');
                $table->index('is_used');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('customer_coupons');
        Schema::dropIfExists('customer_favorites');
        Schema::dropIfExists('customers');
    }
};
