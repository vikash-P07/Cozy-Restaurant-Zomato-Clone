<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('currencies')) {
            Schema::create('currencies', function (Blueprint $table) {
                $table->id();
                $table->string('name', 100);
                $table->string('code', 10)->unique();
                $table->string('symbol', 10);
                $table->string('symbol_position', 10)->default('before');
                $table->decimal('exchange_rate', 12, 6)->default(1.000000);
                $table->boolean('is_default')->default(false);
                $table->boolean('is_active')->default(true);
                $table->timestamp('rate_updated_at')->nullable();
                $table->timestamps();

                $table->index('code');
                $table->index('is_default');
                $table->index('is_active');
            });
        }

        if (!Schema::hasTable('documents')) {
            Schema::create('documents', function (Blueprint $table) {
                $table->id();
                $table->morphs('documentable');
                $table->string('document_type', 100);
                $table->string('document_number', 100)->nullable();
                $table->string('file_path');
                $table->string('file_name');
                $table->string('mime_type', 50)->nullable();
                $table->bigInteger('file_size')->nullable();
                $table->enum('status', ['pending','under_review','approved','rejected','expired'])->default('pending');
                $table->string('rejection_reason')->nullable();
                $table->date('expiry_date')->nullable();
                $table->foreignId('verified_by')->nullable()->constrained('admins')->nullOnDelete();
                $table->timestamp('verified_at')->nullable();
                $table->timestamps();
                $table->softDeletes();

                $table->index('document_type');
                $table->index('status');
            });
        }

        if (!Schema::hasTable('restaurant_categories')) {
            Schema::create('restaurant_categories', function (Blueprint $table) {
                $table->id();
                $table->string('name');
                $table->string('slug')->unique();
                $table->string('icon')->nullable();
                $table->string('image')->nullable();
                $table->text('description')->nullable();
                $table->integer('sort_order')->default(0);
                $table->boolean('is_active')->default(true);
                $table->timestamps();
                $table->softDeletes();

                $table->index('slug');
                $table->index('is_active');
            });
        }

        if (!Schema::hasTable('restaurant_category')) {
            Schema::create('restaurant_category', function (Blueprint $table) {
                $table->id();
                $table->foreignId('restaurant_id')->constrained('restaurants')->cascadeOnDelete();
                $table->foreignId('restaurant_category_id')->constrained('restaurant_categories')->cascadeOnDelete();
                $table->timestamps();

                $table->unique(['restaurant_id', 'restaurant_category_id']);
            });
        }

        if (!Schema::hasTable('restaurant_timings')) {
            Schema::create('restaurant_timings', function (Blueprint $table) {
                $table->id();
                $table->foreignId('restaurant_id')->constrained('restaurants')->cascadeOnDelete();
                $table->enum('day_of_week', ['monday','tuesday','wednesday','thursday','friday','saturday','sunday']);
                $table->boolean('is_open')->default(true);
                $table->time('opens_at')->nullable();
                $table->time('closes_at')->nullable();
                $table->time('break_start')->nullable();
                $table->time('break_end')->nullable();
                $table->boolean('accepts_orders')->default(true);
                $table->timestamps();

                $table->unique(['restaurant_id', 'day_of_week']);
                $table->index('restaurant_id');
                $table->index('day_of_week');
            });
        }

        if (!Schema::hasTable('restaurant_gallery')) {
            Schema::create('restaurant_gallery', function (Blueprint $table) {
                $table->id();
                $table->foreignId('restaurant_id')->constrained('restaurants')->cascadeOnDelete();
                $table->string('image_url');
                $table->string('caption')->nullable();
                $table->enum('category', ['exterior','interior','food','ambiance','kitchen','other'])->default('other');
                $table->integer('sort_order')->default(0);
                $table->boolean('is_featured')->default(false);
                $table->timestamps();
                $table->softDeletes();

                $table->index('restaurant_id');
                $table->index('is_featured');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('restaurant_gallery');
        Schema::dropIfExists('restaurant_timings');
        Schema::dropIfExists('restaurant_category');
        Schema::dropIfExists('restaurant_categories');
        Schema::dropIfExists('documents');
        Schema::dropIfExists('currencies');
    }
};
