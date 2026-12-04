<?php

namespace Tests\Feature;

use App\Models\PeriodTheme;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DatabaseSeederTest extends TestCase
{
    use RefreshDatabase;

    public function test_database_seeder_creates_complete_2025_and_2026_theme_hierarchies_idempotently(): void
    {
        $this->seed(DatabaseSeeder::class);
        $this->seed(DatabaseSeeder::class);

        $yearThemes = PeriodTheme::query()
            ->where('period_type', 'year')
            ->whereIn('year', [2025, 2026])
            ->orderBy('year')
            ->get();

        $this->assertSame([2025, 2026], $yearThemes->pluck('year')->all());
        $this->assertSame(34, PeriodTheme::query()->count());

        foreach ($yearThemes as $yearTheme) {
            $quarters = $yearTheme->children()->orderBy('period_number')->get();
            $this->assertCount(4, $quarters);

            foreach ($quarters as $quarter) {
                $this->assertCount(3, $quarter->children);
            }
        }

        $this->assertSame(
            'Focused on the Mission',
            $yearThemes->last()->children()->where('period_number', 4)->firstOrFail()->title
        );
    }
}
