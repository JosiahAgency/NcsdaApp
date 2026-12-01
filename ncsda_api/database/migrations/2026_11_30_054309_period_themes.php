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
        Schema::create('period_themes', function (Blueprint $table) {
            $table->id();
            $table->string('period_type'); // 'quarter' | 'month'
            $table->unsignedSmallInteger('year');
            $table->unsignedTinyInteger('period_number'); // 1..4 for quarter, 1..12 for month
            $table->string('title');
            $table->string('scripture');
            $table->string('blurb')->nullable();
            $table->timestamps();
            $table->unique(['period_type', 'year', 'period_number']);
        });
    }


    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('period_themes');
    }
};
