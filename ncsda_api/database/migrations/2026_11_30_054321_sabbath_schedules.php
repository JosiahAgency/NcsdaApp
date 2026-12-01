<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('sabbath_schedules', function (Blueprint $table) {
            $table->id();
            $table->date('sabbath_date')->unique();
            $table->string('occasion')->nullable();
            $table->string('theme');
            $table->string('scripture');
            $table->string('speaker');
            $table->string('bulletin_url')->nullable();
            $table->json('order_of_service')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('sabbath_schedules');
    }
};
