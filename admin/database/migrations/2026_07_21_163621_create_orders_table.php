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
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->string('order_code')->unique();
            $table->foreignId('customer_id')->nullable()->constrained('users')->onDelete('set null');
            $table->foreignId('restaurant_id')->nullable()->constrained('restaurants')->onDelete('set null');
            $table->foreignId('delivery_partner_id')->nullable()->constrained('delivery_partners')->onDelete('set null');
            $table->string('customer_name');
            $table->string('restaurant_name');
            $table->string('delivery_partner_name')->nullable();
            $table->decimal('amount', 10, 2);
            $table->string('status')->default('Preparing'); // Preparing, Picked up, On the way, Delivered, Cancelled
            $table->string('eta')->default('25 mins');
            
            // Refunds and Complaints
            $table->string('refund_status')->default('None'); // None, Pending, Approved, Rejected
            $table->string('refund_reason')->nullable();
            $table->decimal('refund_amount', 10, 2)->default(0.00);
            $table->string('complaint_status')->default('None'); // None, Pending, Resolved
            $table->text('complaint_text')->nullable();
            
            // Geolocation and Live tracking
            $table->string('city')->default('Mumbai');
            $table->decimal('latitude', 10, 8)->nullable();
            $table->decimal('longitude', 11, 8)->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};
