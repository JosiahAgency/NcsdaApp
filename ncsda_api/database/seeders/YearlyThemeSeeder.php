<?php

namespace Database\Seeders;

use App\Models\PeriodTheme;
use Illuminate\Database\Seeder;

class YearlyThemeSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        foreach ([2025, 2026] as $year) {
            $yearTheme = PeriodTheme::firstOrCreate(
                [
                    'period_type' => 'year',
                    'year' => $year,
                    'period_number' => 0,
                ],
                [
                    'parent_id' => null,
                    'title' => '',
                    'scripture' => '',
                    'ellen_white_quotation' => null,
                    'description' => null,
                ]
            );

            $quarterThemes = [];
            for ($quarterNumber = 1; $quarterNumber <= 4; $quarterNumber++) {
                $quarterTheme = PeriodTheme::firstOrCreate(
                    [
                        'period_type' => 'quarter',
                        'year' => $year,
                        'period_number' => $quarterNumber,
                    ],
                    [
                        'parent_id' => $yearTheme->id,
                        'title' => '',
                        'scripture' => '',
                        'ellen_white_quotation' => null,
                        'description' => null,
                    ]
                );
                $quarterThemes[$quarterNumber] = $quarterTheme;

                for ($monthNumber = (($quarterNumber - 1) * 3) + 1; $monthNumber <= ($quarterNumber * 3); $monthNumber++) {
                    PeriodTheme::firstOrCreate(
                        [
                            'period_type' => 'month',
                            'year' => $year,
                            'period_number' => $monthNumber,
                        ],
                        [
                            'parent_id' => $quarterTheme->id,
                            'title' => '',
                            'scripture' => '',
                            'ellen_white_quotation' => null,
                            'description' => null,
                        ]
                    );
                }
            }

            if ($year !== 2026) {
                continue;
            }

            $quarterThemes[4]->update([
                'title' => 'Focused on the Mission',
                'scripture' => 'Matthew 28:19–20',
                'ellen_white_quotation' => null,
                'description' => 'A life transformed by Christ is a life sent on mission.',
            ]);

            $months = [
                10 => [
                    'title' => 'Walk in the Light',
                    'scripture' => 'Ephesians 5:8',
                    'description' => 'Living intentionally in truth, prayer, and everyday witness.',
                ],
                11 => [
                    'title' => 'Faithful Stewardship',
                    'scripture' => '1 Peter 4:10',
                    'description' => 'This month we remember that our time, talents and treasure all belong to God.',
                ],
                12 => [
                    'title' => 'Emmanuel: God With Us',
                    'scripture' => 'Matthew 1:23',
                    'description' => 'Celebrating Christ’s presence, grace, and hope at year’s end.',
                ],
            ];

            foreach ($months as $monthNumber => $theme) {
                PeriodTheme::updateOrCreate(
                    [
                        'period_type' => 'month',
                        'year' => 2026,
                        'period_number' => $monthNumber,
                    ],
                    [
                        ...$theme,
                        'parent_id' => $quarterThemes[4]->id,
                        'ellen_white_quotation' => null,
                    ]
                );
            }
        }
    }
}
