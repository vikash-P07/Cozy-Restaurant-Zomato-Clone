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
        Schema::create('notifications', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->text('message');
            $table->string('image_url')->nullable();
            $table->string('target_audience'); // all_customers, all_restaurants, all_delivery_partners, specific_city, specific_users
            $table->text('target_filter')->nullable(); // city name or comma-separated user IDs
            $table->timestamp('scheduled_at')->nullable();
            $table->string('status')->default('sent'); // sent, scheduled, failed
            $table->integer('sent_count')->default(0);
            $table->string('created_by')->default('Admin');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('notifications');
    }
};
