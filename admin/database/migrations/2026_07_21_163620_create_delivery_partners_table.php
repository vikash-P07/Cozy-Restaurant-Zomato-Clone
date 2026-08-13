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
        Schema::create('delivery_partners', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('avatar')->nullable();
            $table->string('phone')->nullable();
            $table->string('email')->nullable();
            $table->string('vehicle_type')->default('bike'); // bike, scooter, cycle
            $table->string('vehicle_number')->nullable();
            $table->string('rc_number')->nullable();
            $table->string('rc_document')->nullable();
            $table->string('insurance_status')->default('valid'); // valid, expired
            $table->string('kyc_status')->default('Pending'); // Pending, Approved, Flagged
            $table->string('status')->default('Active'); // Active, Suspended
            $table->decimal('rating', 3, 2)->default(4.0);
            $table->string('aadhaar_number')->nullable();
            $table->string('driving_license')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('delivery_partners');
    }
};
