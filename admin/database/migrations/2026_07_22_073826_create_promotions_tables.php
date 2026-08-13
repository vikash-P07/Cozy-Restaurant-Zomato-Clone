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
        Schema::create('referral_campaigns', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->decimal('reward_amount', 10, 2);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('referrals', function (Blueprint $table) {
            $table->id();
            $table->foreignId('campaign_id')->constrained('referral_campaigns')->onDelete('cascade');
            $table->string('referred_user');
            $table->string('status')->default('Pending'); // Pending, Successful, Failed
            $table->decimal('payout_amount', 10, 2)->default(0.00);
            $table->timestamps();
        });

        Schema::create('featured_restaurants', function (Blueprint $table) {
            $table->id();
            $table->foreignId('restaurant_id')->constrained('restaurants')->onDelete('cascade');
            $table->string('restaurant_name');
            $table->integer('position')->default(0);
            $table->date('start_date')->nullable();
            $table->date('end_date')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('featured_restaurants');
        Schema::dropIfExists('referrals');
        Schema::dropIfExists('referral_campaigns');
    }
};
