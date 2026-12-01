<?php

namespace Database\Seeders;

use App\Models\ProgramEvent;
use Carbon\CarbonImmutable;
use Carbon\CarbonPeriod;
use Illuminate\Database\Seeder;

class EventsSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $tz = 'Africa/Nairobi';
        $startDate = CarbonImmutable::create(2026, 10, 1, 0, 0, 0, $tz);
        $endDate = CarbonImmutable::create(2026, 12, 31, 0, 0, 0, $tz);

        $rows = [];

        $addEvent = function (
            CarbonImmutable $day,
            int             $sh,
            int             $sm,
            int             $eh,
            int             $em,
            string          $title,
            string          $place,
            string          $ministry,
            bool            $isRecurring = false,
            ?string         $recurrenceRule = null,
            ?string         $description = null,
        ) use (&$rows, $tz): void {
            $startUtc = $day->setTime($sh, $sm)->utc()->toDateTimeString();
            $endUtc = $day->setTime($eh, $em)->utc()->toDateTimeString();

            $rows[] = [
                'title' => $title,
                'description' => $description,
                'start_at' => $startUtc,
                'end_at' => $endUtc,
                'place' => $place,
                'ministry' => $ministry,
                'is_recurring' => $isRecurring,
                'recurrence_rule' => $recurrenceRule,
            ];
        };

        foreach (CarbonPeriod::create($startDate, '1 day', $endDate) as $day) {
            $d = CarbonImmutable::instance($day)->setTimezone($tz);

            match ($d->dayOfWeekIso) {
                CarbonImmutable::WEDNESDAY => $addEvent(
                    $d, 17, 30, 18, 30,
                    'Midweek prayer meeting',
                    'Fellowship hall',
                    'Prayer',
                    true,
                    'FREQ=WEEKLY;BYDAY=WE'
                ),
                CarbonImmutable::FRIDAY => [
                    $addEvent(
                        $d, 17, 30, 19, 0,
                        'Choir rehearsal',
                        'Music room',
                        'Music',
                        true,
                        'FREQ=WEEKLY;BYDAY=FR'
                    ),
                    $addEvent(
                        $d, 19, 0, 20, 0,
                        'Vespers',
                        'Main sanctuary',
                        'Worship',
                        true,
                        'FREQ=WEEKLY;BYDAY=FR'
                    ),
                ],
                CarbonImmutable::SATURDAY => [
                    $addEvent(
                        $d, 7, 50, 9, 43,
                        'Sabbath School',
                        'Main sanctuary and classrooms',
                        'Worship',
                        true,
                        'FREQ=WEEKLY;BYDAY=SA'
                    ),
                    $addEvent(
                        $d, 9, 43, 12, 25,
                        'Divine Service',
                        'Main sanctuary',
                        'Worship',
                        true,
                        'FREQ=WEEKLY;BYDAY=SA'
                    ),
                    $addEvent(
                        $d, 15, 0, 17, 0,
                        'Youth fellowship afternoon',
                        'Youth hall',
                        'Youth (AY)',
                        true,
                        'FREQ=WEEKLY;BYDAY=SA'
                    ),
                ],
                default => null,
            };
        }

        // Special Q4 events
        $addEvent(
            CarbonImmutable::create(2026, 11, 22, 0, 0, 0, $tz),
            14, 0, 16, 0,
            'Church business meeting',
            'Main sanctuary',
            'Church business',
            false,
            null,
            'Reports and decisions for the church family. All members are welcome.'
        );

        $addEvent(
            CarbonImmutable::create(2026, 11, 28, 0, 0, 0, $tz),
            15, 0, 17, 30,
            'Evangelistic campaign launch',
            'Main sanctuary',
            'Evangelism',
            false,
            null,
            'Opening afternoon of the campaign. Invite a friend or neighbour.'
        );

        $addEvent(
            CarbonImmutable::create(2026, 12, 5, 0, 0, 0, $tz),
            15, 0, 17, 0,
            'Pathfinder investiture',
            'Youth hall',
            'Youth (AY)'
        );

        $addEvent(
            CarbonImmutable::create(2026, 12, 18, 0, 0, 0, $tz),
            19, 0, 20, 30,
            'Camp Meeting opening',
            'Main sanctuary',
            'Camp Meeting'
        );

        $addEvent(
            CarbonImmutable::create(2026, 12, 19, 0, 0, 0, $tz),
            14, 0, 16, 30,
            'Camp Meeting afternoon session',
            'Main sanctuary',
            'Camp Meeting'
        );

        $addEvent(
            CarbonImmutable::create(2026, 12, 20, 0, 0, 0, $tz),
            10, 0, 12, 0,
            'Camp Meeting closing',
            'Main sanctuary',
            'Camp Meeting'
        );

        $addEvent(
            CarbonImmutable::create(2026, 12, 26, 0, 0, 0, $tz),
            9, 43, 12, 25,
            'Holy Communion',
            'Main sanctuary',
            'Worship',
            false,
            null,
            "Foot washing and the Lord's Supper during the Divine Service."
        );

        // Idempotent insert: clear existing Q4 2026 events before inserting
        ProgramEvent::whereBetween('start_at', [
            $startDate->utc()->toDateTimeString(),
            $endDate->endOfDay()->utc()->toDateTimeString(),
        ])->delete();

        $now = now();
        foreach ($rows as &$row) {
            $row['created_at'] = $now;
            $row['updated_at'] = $now;
        }
        unset($row);

        ProgramEvent::insert($rows);
    }
}
