<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('order_tracking')) {
            Schema::create('order_tracking', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('delivery_partner_id')->nullable()->constrained('delivery_partners')->nullOnDelete();
                $table->decimal('latitude', 10, 7);
                $table->decimal('longitude', 10, 7);
                $table->decimal('accuracy', 8, 2)->nullable();
                $table->decimal('speed', 6, 2)->nullable();
                $table->decimal('bearing', 6, 2)->nullable();
                $table->string('status', 50)->nullable();
                $table->timestamp('recorded_at')->useCurrent();
                $table->timestamps();

                $table->index('order_id');
                $table->index('delivery_partner_id');
                $table->index('recorded_at');
                $table->index(['order_id', 'recorded_at']);
            });
        }

        if (!Schema::hasTable('order_payments')) {
            Schema::create('order_payments', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->string('payment_method', 50);
                $table->string('gateway', 50)->nullable();
                $table->string('gateway_order_id')->nullable();
                $table->string('gateway_payment_id')->nullable();
                $table->string('gateway_signature')->nullable();
                $table->decimal('amount', 10, 2);
                $table->decimal('gateway_fee', 10, 2)->default(0);
                $table->string('currency', 10)->default('INR');
                $table->enum('status', ['pending', 'initiated', 'captured', 'failed', 'refunded', 'partially_refunded'])->default('pending');
                $table->json('gateway_response')->nullable();
                $table->timestamp('paid_at')->nullable();
                $table->timestamps();

                $table->index('order_id');
                $table->index('gateway_payment_id');
                $table->index('status');
            });
        }

        if (!Schema::hasTable('order_taxes')) {
            Schema::create('order_taxes', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->string('tax_name', 100);
                $table->decimal('tax_rate', 5, 2);
                $table->decimal('taxable_amount', 10, 2);
                $table->decimal('tax_amount', 10, 2);
                $table->string('hsn_code', 20)->nullable();
                $table->timestamps();

                $table->index('order_id');
            });
        }

        if (!Schema::hasTable('order_coupons')) {
            Schema::create('order_coupons', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('coupon_id')->nullable()->constrained('coupons')->nullOnDelete();
                $table->string('coupon_code', 50);
                $table->enum('discount_type', ['flat', 'percentage', 'free_delivery']);
                $table->decimal('discount_value', 10, 2);
                $table->decimal('discount_applied', 10, 2);
                $table->decimal('max_discount_cap', 10, 2)->nullable();
                $table->timestamps();

                $table->index('order_id');
                $table->index('coupon_id');
                $table->index('coupon_code');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('order_coupons');
        Schema::dropIfExists('order_taxes');
        Schema::dropIfExists('order_payments');
        Schema::dropIfExists('order_tracking');
    }
};
