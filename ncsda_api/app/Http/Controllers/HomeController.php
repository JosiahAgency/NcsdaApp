<?php

namespace App\Http\Controllers;

use App\Models\PeriodTheme;
use App\Models\ProgramEvent;
use App\Models\SabbathSchedule;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;

class HomeController extends Controller
{
    private const TZ = 'Africa/Nairobi';

    public function index(): JsonResponse
    {
        // The server decides "now"; the phone's clock and timezone are not trusted.
        $now = CarbonImmutable::now(self::TZ);
        $quarter = intdiv($now->month - 1, 3) + 1;

        $yearTheme = PeriodTheme::forPeriod('year', $now->year, 0)->first();
        $quarterTheme = $yearTheme?->children()
            ->forPeriod('quarter', $now->year, $quarter)
            ->first();
        $monthTheme = $quarterTheme?->children()
            ->forPeriod('month', $now->year, $now->month)
            ->first();

        // The Sabbath in progress, or the most recent one that has started...
        $current = SabbathSchedule::where('sunset_start_at', '<=', $now->utc())
            ->orderByDesc('sunset_start_at')
            ->first();

        // ...and the next one that has not started yet.
        $next = SabbathSchedule::where('sunset_start_at', '>', $now->utc())
            ->orderBy('sunset_start_at')
            ->first();

        $inSabbath = false;
        if ($current?->sunset_start_at) {
            $start = CarbonImmutable::instance($current->sunset_start_at)->setTimezone(self::TZ);
            $end = $current->sunset_end_at
                ? CarbonImmutable::instance($current->sunset_end_at)->setTimezone(self::TZ)
                : $start->addHours(23)->addMinutes(57);
            $inSabbath = $now->betweenIncluded($start, $end);
        }

        // Programme goes out on the Wednesday (noon) before the next Sabbath,
        // and stays "out" through the Sabbath itself.
        $programmeOut = $inSabbath;
        if ($next?->sunset_start_at) {
            $wednesday = CarbonImmutable::instance($next->sunset_start_at)
                ->setTimezone(self::TZ)
                ->subDays(2)
                ->setTime(12, 0);
            $programmeOut = $programmeOut || $now->greaterThanOrEqualTo($wednesday);
        }

        $upcoming = ProgramEvent::where('end_at', '>', $now->utc())
            ->orderBy('start_at')
            ->limit(4)
            ->get()
            ->map(fn (ProgramEvent $e) => [
                'id' => (string) $e->id,
                'title' => $e->title,
                'start' => $e->start_at?->toIso8601String(),
                'end' => $e->end_at?->toIso8601String(),
                'place' => $e->place,
                'ministry' => $e->ministry,
                'description' => $e->description,
            ]);

        return response()->json([
            'as_of' => $now->toIso8601String(),
            'quarter' => $quarter,
            'year' => $now->year,
            'month' => $now->month,
            'in_sabbath' => $inSabbath,
            'programme_out' => $programmeOut,
            'year_theme' => $this->themePayload($yearTheme),
            'quarter_theme' => $this->themePayload($quarterTheme),
            'month_theme' => $this->themePayload($monthTheme),
            'sabbath' => $current,
            'next_sabbath' => $next,
            'upcoming' => $upcoming,
        ]);
    }

    /**
     * @return array<string, mixed>|null
     */
    private function themePayload(?PeriodTheme $theme): ?array
    {
        if ($theme === null || trim($theme->title) === '' || trim($theme->scripture) === '') {
            return null;
        }

        return [
            ...$theme->toArray(),
            'blurb' => $theme->description,
        ];
    }
}
