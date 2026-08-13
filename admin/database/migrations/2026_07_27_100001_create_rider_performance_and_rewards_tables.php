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
        if (!Schema::hasTable('ratings')) {
            Schema::create('ratings', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->onDelete('cascade');
                $table->foreignId('rider_id')->constrained('users')->onDelete('cascade');
                $table->foreignId('customer_id')->constrained('users')->onDelete('cascade');
                $table->decimal('rating', 3, 2);
                $table->text('comment')->nullable();
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('achievements')) {
            Schema::create('achievements', function (Blueprint $table) {
                $table->id();
                $table->foreignId('rider_id')->constrained('users')->onDelete('cascade');
                $table->string('title');
                $table->text('description');
                $table->timestamp('unlocked_at')->nullable();
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('reward_points')) {
            Schema::create('reward_points', function (Blueprint $table) {
                $table->id();
                $table->foreignId('rider_id')->constrained('users')->onDelete('cascade');
                $table->integer('points')->default(0);
                $table->integer('level')->default(1);
                $table->decimal('progress', 5, 2)->default(0.00); // Progress percentage to next level
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('performance_statistics')) {
            Schema::create('performance_statistics', function (Blueprint $table) {
                $table->id();
                $table->foreignId('rider_id')->constrained('users')->onDelete('cascade');
                $table->decimal('overall_rating', 3, 2)->default(5.00);
                $table->decimal('acceptance_rate', 5, 2)->default(100.00);
                $table->decimal('completion_rate', 5, 2)->default(100.00);
                $table->decimal('cancellation_rate', 5, 2)->default(0.00);
                $table->integer('average_delivery_time')->default(25); // In minutes
                $table->integer('today_deliveries')->default(0);
                $table->integer('weekly_deliveries')->default(0);
                $table->integer('monthly_deliveries')->default(0);
                $table->integer('lifetime_deliveries')->default(0);
                $table->timestamps();
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('performance_statistics');
        Schema::dropIfExists('reward_points');
        Schema::dropIfExists('achievements');
        Schema::dropIfExists('ratings');
    }
};
