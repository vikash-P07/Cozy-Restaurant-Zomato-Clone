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
        Schema::table('delivery_partners', function (Blueprint $table) {
            $table->boolean('vehicle_verified')->default(false);
            $table->string('flag_reason')->nullable();
            $table->decimal('base_pay', 8, 2)->default(0.00);
            $table->decimal('incentives', 8, 2)->default(0.00);
            $table->decimal('deductions', 8, 2)->default(0.00);
            $table->decimal('total_earnings', 8, 2)->default(0.00);
            $table->string('payout_status')->default('Pending'); // Paid, Pending
            $table->string('aadhaar_status')->default('Pending'); // Pending, Approved, Rejected
            $table->string('license_status')->default('Pending');
            $table->string('rc_status')->default('Pending');
            $table->date('insurance_expiry_date')->nullable();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('delivery_partners', function (Blueprint $table) {
            $table->dropColumn([
                'vehicle_verified',
                'flag_reason',
                'base_pay',
                'incentives',
                'deductions',
                'total_earnings',
                'payout_status',
                'aadhaar_status',
                'license_status',
                'rc_status',
                'insurance_expiry_date'
            ]);
        });
    }
};
