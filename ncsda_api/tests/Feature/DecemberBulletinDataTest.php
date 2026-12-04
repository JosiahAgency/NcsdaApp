<?php

namespace Tests\Feature;

use App\Models\PeriodTheme;
use App\Models\ProgramEvent;
use App\Models\SabbathSchedule;
use Database\Seeders\EventsSeeder;
use Database\Seeders\HomeSeeder;
use Database\Seeders\YearlyThemeSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DecemberBulletinDataTest extends TestCase
{
    use RefreshDatabase;

    public function test_december_sabbaths_use_the_bulletin_programme(): void
    {
        $this->seed([YearlyThemeSeeder::class, HomeSeeder::class, EventsSeeder::class]);

        $sabbaths = SabbathSchedule::query()
            ->whereBetween('sabbath_date', ['2026-12-01', '2026-12-31'])
            ->orderBy('sabbath_date')
            ->get();

        $this->assertCount(4, $sabbaths);
        foreach ($sabbaths as $sabbath) {
            $this->assertSame('Love Beyond Measure', $sabbath->theme);
            $this->assertSame('Psalm 63:3', $sabbath->scripture);
            $this->assertSame('Pr. Melak A. Tsegaw', $sabbath->speaker);
            $this->assertContains('Sabbath School (7:45am–9:45am)', $sabbath->order_of_service);
            $this->assertContains('Sermon — Pr. Melak A. Tsegaw', $sabbath->order_of_service);
        }

        $this->assertSame(
            'Focused on the Mission',
            PeriodTheme::query()
                ->where('period_type', 'quarter')
                ->where('year', 2026)
                ->where('period_number', 4)
                ->firstOrFail()
                ->title
        );

        $referenceSabbath = SabbathSchedule::query()
            ->where('sabbath_date', '2026-11-28')
            ->firstOrFail();
        $this->assertSame('Holy Communion Sabbath', $referenceSabbath->occasion);
        $this->assertSame('Love Beyond Measure', $referenceSabbath->theme);

        $events = ProgramEvent::query()
            ->whereBetween('start_at', ['2026-12-01 00:00:00', '2026-12-31 23:59:59'])
            ->whereIn('title', ['Sabbath School', 'Divine Service'])
            ->orderBy('start_at')
            ->get();
        $this->assertCount(8, $events);
        $this->assertSame('Sabbath School', $events->first()->title);
        $this->assertSame('Fountain of Hope Sabbath School, Runda', $events->first()->place);
        $this->assertTrue($events->every(fn (ProgramEvent $event): bool => $event->description === null));
    }
}
