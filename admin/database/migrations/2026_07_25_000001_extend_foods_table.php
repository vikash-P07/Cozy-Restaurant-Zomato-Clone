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
        Schema::table('foods', function (Blueprint $table) {
            $table->decimal('discount_price', 10, 2)->default(0.00)->after('price');
            $table->integer('preparation_time')->default(15)->after('discount_price');
            $table->decimal('gst', 5, 2)->default(0.00)->after('preparation_time');
            $table->decimal('packing_charges', 10, 2)->default(0.00)->after('gst');
            $table->text('ingredients')->nullable()->after('packing_charges');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('foods', function (Blueprint $table) {
            $table->dropColumn([
                'discount_price',
                'preparation_time',
                'gst',
                'packing_charges',
                'ingredients'
            ]);
        });
    }
};
