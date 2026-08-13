<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('app_releases', function (Blueprint $table) {
            $table->id();
            $table->string('app_type'); // customer, restaurant, delivery
            $table->string('version_name'); // e.g. 1.0.0
            $table->integer('version_code'); // e.g. 1
            $table->string('build_number')->nullable();
            $table->text('release_notes')->nullable();
            $table->string('min_supported_version'); // e.g. 1.0.0
            $table->integer('min_supported_code'); // e.g. 1
            $table->string('file_path')->nullable(); // path to downloaded file
            $table->string('play_store_url')->nullable(); // URL to Google Play Store / App Store
            $table->string('app_icon_path')->nullable(); // URL or path to custom app icon
            $table->boolean('is_live')->default(false);
            $table->boolean('is_download_enabled')->default(true);
            $table->boolean('is_force_update')->default(false);
            $table->boolean('is_optional_update')->default(false);
            $table->unsignedInteger('downloads_count')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('app_releases');
    }
};
