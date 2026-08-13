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
        Schema::table('orders', function (Blueprint $table) {
            $table->string('payment_method', 60)->default('Cash on Delivery')->after('amount');
            $table->string('payment_status', 30)->default('Pending')->after('payment_method');
            $table->text('delivery_address')->nullable()->after('payment_status');
            $table->text('delivery_instructions')->nullable()->after('delivery_address');
            $table->string('coupon_code', 30)->nullable()->after('delivery_instructions');
            $table->decimal('delivery_tip', 8, 2)->default(0)->after('coupon_code');
            $table->decimal('discount_amount', 8, 2)->default(0)->after('delivery_tip');
            $table->decimal('subtotal', 10, 2)->default(0)->after('discount_amount');
            $table->string('cancellation_reason')->nullable()->after('refund_reason');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('orders', function (Blueprint $table) {
            //
        });
    }
};
