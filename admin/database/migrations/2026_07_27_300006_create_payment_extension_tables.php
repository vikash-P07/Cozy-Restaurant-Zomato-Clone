<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('payments')) {
            Schema::create('payments', function (Blueprint $table) {
                $table->id();
                $table->string('payment_number')->unique();
                $table->morphs('payable');
                $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
                $table->enum('payment_type', ['order_payment','refund','withdrawal','settlement','wallet_topup','commission','tip','bonus']);
                $table->enum('payment_method', ['cod','razorpay','wallet','upi','netbanking','card','bank_transfer']);
                $table->string('gateway', 50)->nullable();
                $table->string('gateway_txn_id')->nullable();
                $table->string('gateway_order_id')->nullable();
                $table->decimal('amount', 12, 2);
                $table->decimal('fee', 10, 2)->default(0);
                $table->decimal('net_amount', 12, 2);
                $table->string('currency', 10)->default('INR');
                $table->enum('status', ['pending','processing','completed','failed','refunded','cancelled'])->default('pending');
                $table->text('notes')->nullable();
                $table->json('meta')->nullable();
                $table->timestamp('processed_at')->nullable();
                $table->timestamps();
                $table->softDeletes();

                $table->index('user_id');
                $table->index('payment_type');
                $table->index('payment_method');
                $table->index('status');
                $table->index('gateway_txn_id');
                $table->index('created_at');
            });
        }

        if (!Schema::hasTable('refunds')) {
            Schema::create('refunds', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('payment_id')->nullable()->constrained('payments')->nullOnDelete();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->string('refund_number')->unique();
                $table->decimal('refund_amount', 10, 2);
                $table->enum('refund_method', ['original', 'wallet', 'bank_transfer']);
                $table->enum('status', ['pending','processing','completed','failed','rejected'])->default('pending');
                $table->string('reason', 255)->nullable();
                $table->text('admin_notes')->nullable();
                $table->string('gateway_refund_id')->nullable();
                $table->json('gateway_response')->nullable();
                $table->timestamp('requested_at')->useCurrent();
                $table->timestamp('processed_at')->nullable();
                $table->timestamps();
                $table->softDeletes();

                $table->index('order_id');
                $table->index('user_id');
                $table->index('status');
            });
        }

        if (!Schema::hasTable('commissions')) {
            Schema::create('commissions', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('restaurant_id')->constrained('restaurants')->cascadeOnDelete();
                $table->foreignId('delivery_partner_id')->nullable()->constrained('delivery_partners')->nullOnDelete();
                $table->decimal('order_subtotal', 10, 2);
                $table->decimal('restaurant_commission_rate', 5, 2);
                $table->decimal('restaurant_commission_amount', 10, 2);
                $table->decimal('delivery_commission_rate', 5, 2)->default(0);
                $table->decimal('delivery_commission_amount', 10, 2)->default(0);
                $table->decimal('platform_revenue', 10, 2);
                $table->decimal('gst_amount', 10, 2)->default(0);
                $table->enum('status', ['pending','settled','disputed'])->default('pending');
                $table->timestamp('settled_at')->nullable();
                $table->timestamps();

                $table->index('order_id');
                $table->index('restaurant_id');
                $table->index('delivery_partner_id');
                $table->index('status');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('commissions');
        Schema::dropIfExists('refunds');
        Schema::dropIfExists('payments');
    }
};
