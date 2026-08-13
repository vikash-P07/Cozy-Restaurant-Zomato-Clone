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
        // 1. Create restaurant_documents table
        Schema::create('restaurant_documents', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('restaurant_id');
            $table->string('document_type'); // fssai_license, gst_certificate, owner_id, restaurant_license, cancelled_cheque
            $table->string('document_path');
            $table->string('status')->default('Pending'); // Pending, Approved, Rejected
            $table->string('reason')->nullable();
            $table->timestamps();

            $table->foreign('restaurant_id')->references('id')->on('restaurants')->onDelete('cascade');
        });

        // 2. Create restaurant_bank_accounts table
        Schema::create('restaurant_bank_accounts', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('restaurant_id');
            $table->string('account_name');
            $table->string('account_number');
            $table->string('ifsc_code');
            $table->string('bank_name')->nullable();
            $table->string('upi_id')->nullable();
            $table->string('status')->default('Pending'); // Pending, Approved, Rejected
            $table->timestamps();

            $table->foreign('restaurant_id')->references('id')->on('restaurants')->onDelete('cascade');
        });

        // 3. Create restaurant_images table
        Schema::create('restaurant_images', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('restaurant_id');
            $table->string('image_path');
            $table->string('image_type')->default('gallery'); // gallery, cover, logo, menu
            $table->timestamps();

            $table->foreign('restaurant_id')->references('id')->on('restaurants')->onDelete('cascade');
        });

        // 4. Create restaurant_locations table
        Schema::create('restaurant_locations', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('restaurant_id');
            $table->double('latitude');
            $table->double('longitude');
            $table->text('address');
            $table->string('city')->nullable();
            $table->string('pincode')->nullable();
            $table->decimal('delivery_radius', 5, 2)->default(5.00); // in kms
            $table->timestamps();

            $table->foreign('restaurant_id')->references('id')->on('restaurants')->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('restaurant_locations');
        Schema::dropIfExists('restaurant_images');
        Schema::dropIfExists('restaurant_bank_accounts');
        Schema::dropIfExists('restaurant_documents');
    }
};
