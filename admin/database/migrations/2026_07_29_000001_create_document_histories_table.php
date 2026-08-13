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
        if (!Schema::hasTable('document_histories')) {
            Schema::create('document_histories', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('document_id');
                $table->string('old_file_path')->nullable();
                $table->string('new_file_path')->nullable();
                $table->string('status', 50); // pending, approved, rejected, reupload_requested, resubmitted
                $table->string('action', 50); // uploaded, approved, rejected, reupload_requested, resubmitted
                $table->text('remarks')->nullable();
                $table->string('action_by_type')->nullable(); // admin, restaurant, delivery_partner
                $table->unsignedBigInteger('action_by_id')->nullable();
                $table->timestamps();

                $table->foreign('document_id')->references('id')->on('documents')->onDelete('cascade');
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('document_histories');
    }
};
