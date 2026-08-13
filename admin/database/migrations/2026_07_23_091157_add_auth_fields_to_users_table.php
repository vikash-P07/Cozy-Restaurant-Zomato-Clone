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
        Schema::table('users', function (Blueprint $table) {
            $table->string('country_code', 5)->nullable()->after('phone');
            $table->string('profile_photo')->nullable()->after('avatar');
            $table->string('login_provider')->default('email')->after('role');
            $table->string('google_id')->nullable()->after('login_provider');
            $table->string('apple_id')->nullable()->after('google_id');
            $table->boolean('is_phone_verified')->default(false)->after('apple_id');
            $table->boolean('is_email_verified')->default(false)->after('is_phone_verified');
            $table->string('otp', 6)->nullable()->after('is_email_verified');
            $table->timestamp('otp_expiry')->nullable()->after('otp');
            $table->string('device_token')->nullable()->after('status');
            $table->timestamp('last_login')->nullable()->after('device_token');
            $table->softDeletes()->after('updated_at');

            // Add indexes
            $table->index('phone');
            $table->index('status');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropIndex(['phone']);
            $table->dropIndex(['status']);

            $table->dropColumn([
                'country_code',
                'profile_photo',
                'login_provider',
                'google_id',
                'apple_id',
                'is_phone_verified',
                'is_email_verified',
                'otp',
                'otp_expiry',
                'device_token',
                'last_login',
                'deleted_at'
            ]);
        });
    }
};
