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
        Schema::table('restaurants', function (Blueprint $table) {
            if (!Schema::hasColumn('restaurants', 'delivery_time')) {
                $table->integer('delivery_time')->default(30)->after('status');
            }
            if (!Schema::hasColumn('restaurants', 'distance')) {
                $table->decimal('distance', 8, 2)->default(1.50)->after('delivery_time');
            }
            if (!Schema::hasColumn('restaurants', 'contact_number')) {
                $table->string('contact_number')->nullable()->after('distance');
            }
            if (!Schema::hasColumn('restaurants', 'description')) {
                $table->text('description')->nullable()->after('contact_number');
            }
        });

        Schema::table('orders', function (Blueprint $table) {
            if (!Schema::hasColumn('orders', 'pickup_otp')) {
                $table->string('pickup_otp', 6)->nullable()->after('delivery_instructions');
            }
            if (!Schema::hasColumn('orders', 'delivery_otp')) {
                $table->string('delivery_otp', 6)->nullable()->after('pickup_otp');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('restaurants', function (Blueprint $table) {
            $table->dropColumn(['delivery_time', 'distance', 'contact_number', 'description']);
        });

        Schema::table('orders', function (Blueprint $table) {
            $table->dropColumn(['pickup_otp', 'delivery_otp']);
        });
    }
};
