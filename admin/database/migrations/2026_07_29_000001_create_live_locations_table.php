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
        if (!Schema::hasTable('live_locations')) {
            Schema::create('live_locations', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('rider_id');
                $table->unsignedBigInteger('order_id')->nullable();
                $table->decimal('latitude', 10, 8);
                $table->decimal('longitude', 11, 8);
                $table->decimal('accuracy', 8, 2)->nullable();
                $table->decimal('heading', 8, 2)->nullable();
                $table->decimal('speed', 8, 2)->nullable();
                $table->timestamps();

                $table->foreign('rider_id')->references('id')->on('users')->onDelete('cascade');
                $table->foreign('order_id')->references('id')->on('orders')->onDelete('set null');

                $table->index('rider_id');
                $table->index('order_id');
                $table->index(['latitude', 'longitude']);
                $table->index('created_at');
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('live_locations');
    }
};
