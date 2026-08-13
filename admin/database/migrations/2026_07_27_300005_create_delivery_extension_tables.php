<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('delivery_assignments')) {
            Schema::create('delivery_assignments', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('delivery_partner_id')->constrained('delivery_partners')->cascadeOnDelete();
                $table->enum('status', ['pending','accepted','rejected','cancelled','picked_up','delivered','failed'])->default('pending');
                $table->tinyInteger('attempt_number')->default(1);
                $table->decimal('distance_km', 8, 2)->nullable();
                $table->decimal('estimated_earnings', 10, 2)->nullable();
                $table->timestamp('assigned_at')->useCurrent();
                $table->timestamp('accepted_at')->nullable();
                $table->timestamp('rejected_at')->nullable();
                $table->timestamp('picked_up_at')->nullable();
                $table->timestamp('delivered_at')->nullable();
                $table->string('rejection_reason')->nullable();
                $table->timestamps();

                $table->index('order_id');
                $table->index('delivery_partner_id');
                $table->index('status');
                $table->index(['order_id', 'status']);
                $table->index(['delivery_partner_id', 'status']);
            });
        }

        if (!Schema::hasTable('delivery_locations')) {
            Schema::create('delivery_locations', function (Blueprint $table) {
                $table->id();
                $table->foreignId('delivery_partner_id')->constrained('delivery_partners')->cascadeOnDelete();
                $table->foreignId('order_id')->nullable()->constrained('orders')->nullOnDelete();
                $table->decimal('latitude', 10, 7);
                $table->decimal('longitude', 10, 7);
                $table->decimal('accuracy', 8, 2)->nullable();
                $table->decimal('speed', 6, 2)->nullable();
                $table->decimal('bearing', 6, 2)->nullable();
                $table->boolean('is_online')->default(true);
                $table->timestamp('recorded_at')->useCurrent();
                $table->timestamps();

                $table->index('delivery_partner_id');
                $table->index('order_id');
                $table->index('is_online');
                $table->index('recorded_at');
            });
        }

        if (!Schema::hasTable('delivery_history')) {
            Schema::create('delivery_history', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('delivery_partner_id')->constrained('delivery_partners')->cascadeOnDelete();
                $table->foreignId('assignment_id')->constrained('delivery_assignments')->cascadeOnDelete();
                $table->decimal('pickup_latitude', 10, 7)->nullable();
                $table->decimal('pickup_longitude', 10, 7)->nullable();
                $table->decimal('dropoff_latitude', 10, 7)->nullable();
                $table->decimal('dropoff_longitude', 10, 7)->nullable();
                $table->decimal('distance_km', 8, 2)->nullable();
                $table->integer('duration_minutes')->nullable();
                $table->decimal('earnings', 10, 2)->default(0);
                $table->decimal('tip_amount', 10, 2)->default(0);
                $table->decimal('bonus_amount', 10, 2)->default(0);
                $table->timestamp('pickup_at')->nullable();
                $table->timestamp('delivered_at')->nullable();
                $table->timestamps();

                $table->index('order_id');
                $table->index('delivery_partner_id');
                $table->index('delivered_at');
            });
        }

        if (!Schema::hasTable('delivery_ratings')) {
            Schema::create('delivery_ratings', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('delivery_partner_id')->constrained('delivery_partners')->cascadeOnDelete();
                $table->foreignId('customer_id')->constrained('users')->cascadeOnDelete();
                $table->tinyInteger('customer_to_rider_rating')->unsigned()->nullable();
                $table->text('customer_to_rider_comment')->nullable();
                $table->tinyInteger('rider_to_customer_rating')->unsigned()->nullable();
                $table->text('rider_to_customer_comment')->nullable();
                $table->timestamps();

                $table->unique(['order_id', 'delivery_partner_id']);
                $table->index('delivery_partner_id');
                $table->index('customer_id');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('delivery_ratings');
        Schema::dropIfExists('delivery_history');
        Schema::dropIfExists('delivery_locations');
        Schema::dropIfExists('delivery_assignments');
    }
};
