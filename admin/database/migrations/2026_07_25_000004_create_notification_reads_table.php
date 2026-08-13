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
        // 1. Add extra columns to notifications table if they don't exist
        Schema::table('notifications', function (Blueprint $table) {
            if (!Schema::hasColumn('notifications', 'restaurant_id')) {
                $table->unsignedBigInteger('restaurant_id')->nullable()->after('id');
            }
            if (!Schema::hasColumn('notifications', 'type')) {
                $table->string('type')->default('system_announcement')->after('restaurant_id');
            }
            if (!Schema::hasColumn('notifications', 'priority')) {
                $table->string('priority')->default('normal')->after('type'); // high, normal
            }
            if (!Schema::hasColumn('notifications', 'action_type')) {
                $table->string('action_type')->nullable()->after('priority'); // order, earnings, review, menu
            }
            if (!Schema::hasColumn('notifications', 'action_id')) {
                $table->string('action_id')->nullable()->after('action_type');
            }
        });

        // 2. Create notification_reads table
        if (!Schema::hasTable('notification_reads')) {
            Schema::create('notification_reads', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('notification_id');
                $table->unsignedBigInteger('restaurant_id');
                $table->timestamp('read_at')->nullable();
                $table->timestamps();

                $table->unique(['notification_id', 'restaurant_id']);
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('notification_reads');
    }
};
