<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('admins', function (Blueprint $table) {
            // Status: active, inactive, suspended
            $table->enum('status', ['active', 'inactive', 'suspended'])->default('active')->after('role');
            // Required by Laravel's Authenticatable for "Remember Me"
            $table->rememberToken()->after('status');
            // Login attempt tracking
            $table->integer('login_attempts')->default(0)->after('remember_token');
            $table->timestamp('locked_until')->nullable()->after('login_attempts');
        });
    }

    public function down(): void
    {
        Schema::table('admins', function (Blueprint $table) {
            $table->dropColumn(['status', 'remember_token', 'login_attempts', 'locked_until']);
        });
    }
};
