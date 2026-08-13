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
        Schema::create('restaurants', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('logo')->nullable();
            $table->string('cuisine_type')->default('North Indian');
            $table->string('city')->default('Mumbai');
            $table->text('address')->nullable();
            $table->decimal('commission_rate', 5, 2)->default(12.00);
            $table->decimal('rating', 3, 2)->default(4.0);
            $table->string('status')->default('Pending'); // Active, Pending, Suspended
            
            // Owner and KYC Verification fields
            $table->string('owner_name')->nullable();
            $table->string('owner_phone')->nullable();
            $table->string('owner_email')->nullable();
            $table->string('bank_name')->nullable();
            $table->string('bank_account')->nullable();
            $table->string('bank_ifsc')->nullable();
            $table->string('fssai_license')->nullable();
            $table->string('gst_certificate')->nullable();
            $table->string('pan_card')->nullable();
            $table->string('fssai_status')->default('Pending'); // Pending, Approved, Rejected
            $table->string('gst_status')->default('Pending');
            $table->string('pan_status')->default('Pending');
            $table->string('bank_status')->default('Pending');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('restaurants');
    }
};
