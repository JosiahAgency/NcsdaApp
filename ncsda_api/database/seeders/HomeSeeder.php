<?php

namespace Database\Seeders;

use App\Models\PeriodTheme;
use App\Models\SabbathSchedule;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;

class HomeSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $tz = 'Africa/Nairobi';

        // 1. Quarter 4 Theme (2026)
        PeriodTheme::updateOrCreate(
            [
                'period_type' => 'quarter',
                'year' => 2026,
                'period_number' => 4,
            ],
            [
                'title' => 'Focused on the Mission',
                'scripture' => 'Matthew 28:19–20',
                'blurb' => 'A life transformed by Christ is a life sent on mission.',
            ]
        );

        // 2. Month Themes for Q4 (10 = October, 11 = November, 12 = December)
        $months = [
            10 => [
                'title' => 'Walk in the Light',
                'scripture' => 'Ephesians 5:8',
                'blurb' => 'Living intentionally in truth, prayer, and everyday witness.',
            ],
            11 => [
                'title' => 'Faithful Stewardship',
                'scripture' => '1 Peter 4:10',
                'blurb' => 'This month we remember that our time, talents and treasure all belong to God.',
            ],
            12 => [
                'title' => 'Emmanuel: God With Us',
                'scripture' => 'Matthew 1:23',
                'blurb' => 'Celebrating Christ’s presence, grace, and hope at year’s end.',
            ],
        ];

        foreach ($months as $monthNumber => $theme) {
            PeriodTheme::updateOrCreate(
                [
                    'period_type' => 'month',
                    'year' => 2026,
                    'period_number' => $monthNumber,
                ],
                $theme
            );
        }

        $bulletinOrderOfService = [
            'Sabbath School (7:45am–9:45am)',
            'Morning Manna / Quiet Hour — Prayer Ministry / Sis. Betty Okong’o',
            'Song Service — Choristers',
            'Mission Reading — Bro. Layelle Otieno',
            'Welcome to Sabbath School — Sis. Betty Okong’o / Choristers',
            'Church At Study — Lesson Teachers / Online Panelists',
            'Closing Remarks / Song / Prayer — Sis. Betty Okong’o / Choristers',
            'Special Thought — Departmental Representative',
            'Announcements — Eld. Daniel Matoke',
            'Divine Service (9:45am–11:45am)',
            'Worship Through Music — Choristers',
            'Doxology — Choristers / Pr. Melak A. Tsegaw',
            'Welcome & Introduction — Eld. Jeremiah Siage',
            'Prayer Session — Eld. Kennedy M. Bosire',
            'Tithes & Offerings — TOB Promotion / Eld. Michael Orata',
            'Children’s Sermon — Tr. Megyn Dacha',
            'Scripture Reading (Psalm 63:3) — Sis. Marrein Ochola',
            'Opening Song — Choristers',
            'Special Item — Choristers',
            'Sermon — Pr. Melak A. Tsegaw',
            'Closing Song — Choristers',
            'Benediction — Pr. Melak A. Tsegaw',
            'Prayer Session / Worship in Music — Pastorate / Choristers',
            'Closing Remarks / Postlude — Eld. Joash Aluoch',
        ];

        // 3. Q4 Sabbaths (Oct–Dec 2026)
        $sabbaths = [
            '2026-10-03' => [
                'occasion' => 'Stewardship Sabbath',
                'theme' => 'Wholehearted Devotion',
                'scripture' => 'Matthew 6:21',
                'speaker' => 'Pr. D. Ochieng',
                'bulletin_url' => null,
                'order_of_service' => ['Call to Worship', 'Opening Hymn', 'Sabbath School Review', 'Tithes & Offerings', 'Sermon', 'Closing Blessing'],
            ],
            '2026-10-10' => [
                'occasion' => null,
                'theme' => 'The Shield of Faith',
                'scripture' => 'Ephesians 6:16',
                'speaker' => 'Elder P. Kamau',
                'bulletin_url' => null,
                'order_of_service' => null,
            ],
            '2026-10-17' => [
                'occasion' => 'Education Sabbath',
                'theme' => 'Wisdom That Endures',
                'scripture' => 'Proverbs 4:7',
                'speaker' => 'Dr. R. Wanjiku',
                'bulletin_url' => null,
                'order_of_service' => null,
            ],
            '2026-10-24' => [
                'occasion' => null,
                'theme' => 'Abiding in the Vine',
                'scripture' => 'John 15:5',
                'speaker' => 'Pr. J. Mwangi',
                'bulletin_url' => null,
                'order_of_service' => null,
            ],
            '2026-10-31' => [
                'occasion' => null,
                'theme' => 'Standing Firm in Grace',
                'scripture' => '1 Corinthians 16:13',
                'speaker' => 'Pr. S. Mutua',
                'bulletin_url' => null,
                'order_of_service' => null,
            ],
            '2026-11-07' => [
                'occasion' => 'Pathfinders Sabbath',
                'theme' => 'Anchored in Hope',
                'scripture' => 'Hebrews 6:19',
                'speaker' => 'Pr. J. Mwangi',
                'bulletin_url' => null,
                'order_of_service' => ['Pathfinder Processional', 'Pathfinder Pledge & Law', 'Scripture Reading', 'Special Music', 'Sermon', 'Dedication'],
            ],
            '2026-11-14' => [
                'occasion' => null,
                'theme' => 'Generous Hearts',
                'scripture' => '2 Corinthians 9:7',
                'speaker' => 'Elder M. Njoroge',
                'bulletin_url' => null,
                'order_of_service' => null,
            ],
            '2026-11-21' => [
                'occasion' => null,
                'theme' => 'Trusted With Little and Much',
                'scripture' => 'Luke 16:10',
                'speaker' => 'Pr. D. Ochieng',
                'bulletin_url' => null,
                'order_of_service' => null,
            ],
            '2026-11-28' => [
                'occasion' => 'Holy Communion Sabbath',
                'theme' => 'Love Beyond Measure',
                'scripture' => 'Psalm 63:3',
                'speaker' => 'Pr. Melak A. Tsegaw',
                'bulletin_url' => null,
                'order_of_service' => $bulletinOrderOfService,
            ],
            '2026-12-05' => [
                'occasion' => 'Worship at Fountain of Hope Sabbath School',
                'theme' => 'Love Beyond Measure',
                'scripture' => 'Psalm 63:3',
                'speaker' => 'Pr. Melak A. Tsegaw',
                'bulletin_url' => null,
                'order_of_service' => $bulletinOrderOfService,
            ],
            '2026-12-12' => [
                'occasion' => null,
                'theme' => 'Love Beyond Measure',
                'scripture' => 'Psalm 63:3',
                'speaker' => 'Pr. Melak A. Tsegaw',
                'bulletin_url' => null,
                'order_of_service' => $bulletinOrderOfService,
            ],
            '2026-12-19' => [
                'occasion' => 'Children’s Ministry Graduation',
                'theme' => 'Love Beyond Measure',
                'scripture' => 'Psalm 63:3',
                'speaker' => 'Pr. Melak A. Tsegaw',
                'bulletin_url' => null,
                'order_of_service' => $bulletinOrderOfService,
            ],
            '2026-12-26' => [
                'occasion' => null,
                'theme' => 'Love Beyond Measure',
                'scripture' => 'Psalm 63:3',
                'speaker' => 'Pr. Melak A. Tsegaw',
                'bulletin_url' => null,
                'order_of_service' => $bulletinOrderOfService,
            ],
        ];

        foreach ($sabbaths as $dateStr => $details) {
            $sabbathDate = CarbonImmutable::parse($dateStr, $tz);

            SabbathSchedule::updateOrCreate(
                ['sabbath_date' => $sabbathDate->toDateString()],
                [
                    'occasion' => $details['occasion'],
                    'theme' => $details['theme'],
                    'scripture' => $details['scripture'],
                    'speaker' => $details['speaker'],
                    'bulletin_url' => $details['bulletin_url'],
                    'order_of_service' => $details['order_of_service'],
                ]
            );
        }
    }
}
