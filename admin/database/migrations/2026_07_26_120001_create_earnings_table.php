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
        Schema::create('earnings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('rider_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('order_id')->constrained('orders')->onDelete('cascade');
            $table->decimal('base_delivery_fee', 10, 2)->default(40.00);
            $table->decimal('distance_charges', 10, 2)->default(0.00);
            $table->decimal('peak_hour_bonus', 10, 2)->default(0.00);
            $table->decimal('rain_bonus', 10, 2)->default(0.00);
            $table->decimal('festival_bonus', 10, 2)->default(0.00);
            $table->decimal('customer_tip', 10, 2)->default(0.00);
            $table->decimal('referral_bonus', 10, 2)->default(0.00);
            $table->decimal('other_incentives', 10, 2)->default(0.00);
            $table->decimal('admin_commission', 10, 2)->default(0.00);
            $table->decimal('tax_deduction', 10, 2)->default(0.00);
            $table->decimal('amount', 10, 2)->default(0.00); // Final Rider Earnings
            $table->string('status')->default('Pending'); // Pending, Settled
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('earnings');
    }
};
