<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('carts')) {
            Schema::create('carts', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->foreignId('restaurant_id')->nullable()->constrained('restaurants')->nullOnDelete();
                $table->string('coupon_code', 50)->nullable();
                $table->decimal('subtotal', 10, 2)->default(0);
                $table->decimal('discount_amount', 10, 2)->default(0);
                $table->decimal('delivery_fee', 10, 2)->default(0);
                $table->decimal('tax_amount', 10, 2)->default(0);
                $table->decimal('total', 10, 2)->default(0);
                $table->enum('status', ['active', 'abandoned', 'converted'])->default('active');
                $table->timestamp('expires_at')->nullable();
                $table->timestamps();

                $table->index('user_id');
                $table->index('restaurant_id');
                $table->index('status');
            });
        }

        if (!Schema::hasTable('cart_items')) {
            Schema::create('cart_items', function (Blueprint $table) {
                $table->id();
                $table->foreignId('cart_id')->constrained('carts')->cascadeOnDelete();
                $table->foreignId('food_id')->constrained('foods')->cascadeOnDelete();
                $table->foreignId('variant_id')->nullable()->constrained('food_variants')->nullOnDelete();
                $table->integer('quantity')->unsigned()->default(1);
                $table->decimal('unit_price', 10, 2);
                $table->decimal('addon_price', 10, 2)->default(0);
                $table->decimal('total_price', 10, 2);
                $table->json('addons')->nullable()->comment('Selected addons with id, name, price');
                $table->text('special_instructions')->nullable();
                $table->timestamps();

                $table->index('cart_id');
                $table->index('food_id');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('cart_items');
        Schema::dropIfExists('carts');
    }
};
