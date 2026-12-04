<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('period_themes', function (Blueprint $table) {
            $table->unsignedBigInteger('parent_id')->nullable()->after('id');
            $table->text('ellen_white_quotation')->nullable()->after('scripture');
            $table->text('description')->nullable()->after('ellen_white_quotation');
            $table->index(
                ['parent_id', 'period_type', 'period_number'],
                'period_themes_parent_type_number_index'
            );
        });

        Schema::table('period_themes', function (Blueprint $table) {
            $table->foreign('parent_id')
                ->references('id')
                ->on('period_themes')
                ->restrictOnDelete();
        });

        DB::transaction(function (): void {
            DB::table('period_themes')
                ->whereNotNull('blurb')
                ->update(['description' => DB::raw('blurb')]);

            $years = DB::table('period_themes')
                ->distinct()
                ->orderBy('year')
                ->pluck('year');

            foreach ($years as $yearValue) {
                $year = (int) $yearValue;
                $timestamp = now();
                $yearId = DB::table('period_themes')->insertGetId([
                    'period_type' => 'year',
                    'year' => $year,
                    'period_number' => 0,
                    'title' => '',
                    'scripture' => '',
                    'ellen_white_quotation' => null,
                    'description' => null,
                    'blurb' => null,
                    'created_at' => $timestamp,
                    'updated_at' => $timestamp,
                ]);

                for ($quarter = 1; $quarter <= 4; $quarter++) {
                    $quarterId = DB::table('period_themes')
                        ->where('period_type', 'quarter')
                        ->where('year', $year)
                        ->where('period_number', $quarter)
                        ->value('id');

                    if ($quarterId === null) {
                        $quarterId = DB::table('period_themes')->insertGetId([
                            'period_type' => 'quarter',
                            'year' => $year,
                            'period_number' => $quarter,
                            'title' => '',
                            'scripture' => '',
                            'ellen_white_quotation' => null,
                            'description' => null,
                            'blurb' => null,
                            'created_at' => $timestamp,
                            'updated_at' => $timestamp,
                        ]);
                    }

                    DB::table('period_themes')
                        ->where('id', $quarterId)
                        ->update(['parent_id' => $yearId]);

                    for ($monthNumber = (($quarter - 1) * 3) + 1; $monthNumber <= ($quarter * 3); $monthNumber++) {
                        $monthId = DB::table('period_themes')
                            ->where('period_type', 'month')
                            ->where('year', $year)
                            ->where('period_number', $monthNumber)
                            ->value('id');

                        if ($monthId === null) {
                            $monthId = DB::table('period_themes')->insertGetId([
                                'period_type' => 'month',
                                'year' => $year,
                                'period_number' => $monthNumber,
                                'title' => '',
                                'scripture' => '',
                                'ellen_white_quotation' => null,
                                'description' => null,
                                'blurb' => null,
                                'created_at' => $timestamp,
                                'updated_at' => $timestamp,
                            ]);
                        }

                        DB::table('period_themes')
                            ->where('id', $monthId)
                            ->update(['parent_id' => $quarterId]);
                    }
                }
            }
        });

        Schema::table('period_themes', function (Blueprint $table) {
            $table->dropColumn('blurb');
        });
    }

    public function down(): void
    {
        Schema::table('period_themes', function (Blueprint $table) {
            $table->text('blurb')->nullable();
        });

        DB::table('period_themes')->update(['blurb' => DB::raw('description')]);

        Schema::table('period_themes', function (Blueprint $table) {
            $table->dropForeign(['parent_id']);
            $table->dropIndex('period_themes_parent_type_number_index');
            $table->dropColumn(['parent_id', 'ellen_white_quotation', 'description']);
        });
    }
};
