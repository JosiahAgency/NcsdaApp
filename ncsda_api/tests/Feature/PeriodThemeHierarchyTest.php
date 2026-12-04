<?php

namespace Tests\Feature;

use App\Models\PeriodTheme;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

class PeriodThemeHierarchyTest extends TestCase
{
    use RefreshDatabase;

    public function test_home_returns_the_themes_for_the_current_year_quarter_and_month(): void
    {
        $this->travelTo('2026-02-15 12:00:00');

        $yearTheme = PeriodTheme::create([
            'period_type' => 'year',
            'year' => 2026,
            'period_number' => 0,
            'title' => 'A Year of Hope',
            'scripture' => 'Romans 15:13',
            'ellen_white_quotation' => 'Year-level quotation.',
            'description' => 'The annual church theme.',
        ]);
        $quarterTheme = $yearTheme->children()
            ->where('period_number', 1)
            ->firstOrFail();
        $quarterTheme->update([
            'title' => 'Growing in Grace',
            'scripture' => '2 Peter 3:18',
            'ellen_white_quotation' => 'Quarter-level quotation.',
            'description' => 'The first quarter theme.',
        ]);
        $monthTheme = $quarterTheme->children()
            ->where('period_number', 2)
            ->firstOrFail();
        $monthTheme->update([
            'title' => 'Love in Action',
            'scripture' => '1 John 3:18',
            'ellen_white_quotation' => 'Month-level quotation.',
            'description' => 'The February theme.',
        ]);

        $response = $this->getJson('/api/v1/home');

        $response->assertOk()
            ->assertJsonPath('year_theme.title', 'A Year of Hope')
            ->assertJsonPath('year_theme.scripture', 'Romans 15:13')
            ->assertJsonPath('year_theme.ellen_white_quotation', 'Year-level quotation.')
            ->assertJsonPath('year_theme.description', 'The annual church theme.')
            ->assertJsonPath('quarter_theme.title', 'Growing in Grace')
            ->assertJsonPath('quarter_theme.year', 2026)
            ->assertJsonPath('quarter_theme.ellen_white_quotation', 'Quarter-level quotation.')
            ->assertJsonPath('month_theme.title', 'Love in Action')
            ->assertJsonPath('month_theme.year', 2026)
            ->assertJsonPath('month_theme.ellen_white_quotation', 'Month-level quotation.');
        $response->assertJsonPath('month_theme.description', 'The February theme.')
            ->assertJsonPath('month_theme.blurb', 'The February theme.');
    }

    public function test_year_themes_create_four_quarters_with_three_months_each(): void
    {
        $yearTheme = PeriodTheme::create([
            'period_type' => 'year',
            'year' => 2026,
            'period_number' => 0,
            'title' => 'A Year of Hope',
            'scripture' => 'Romans 15:13',
            'ellen_white_quotation' => 'Year-level quotation.',
        ]);
        $quarters = $yearTheme->children()->orderBy('period_number')->get();

        $this->assertCount(4, $quarters);
        $this->assertSame(
            [3, 3, 3, 3],
            $quarters->map(fn (PeriodTheme $quarter): int => $quarter->children()->count())->all()
        );
    }

    public function test_a_month_cannot_be_created_under_a_year_theme(): void
    {
        $yearTheme = PeriodTheme::create([
            'period_type' => 'year',
            'year' => 2026,
            'period_number' => 0,
            'title' => 'A Year of Hope',
            'scripture' => 'Romans 15:13',
            'ellen_white_quotation' => 'Year-level quotation.',
        ]);

        $this->expectException(ValidationException::class);

        PeriodTheme::create([
            'parent_id' => $yearTheme->id,
            'period_type' => 'month',
            'year' => 2026,
            'period_number' => 2,
            'title' => 'Love in Action',
            'scripture' => '1 John 3:18',
            'ellen_white_quotation' => 'Month-level quotation.',
        ]);
    }

    public function test_home_omits_an_incomplete_migrated_year_theme(): void
    {
        $this->travelTo('2026-02-15 12:00:00');

        PeriodTheme::create([
            'period_type' => 'year',
            'year' => 2026,
            'period_number' => 0,
            'title' => '',
            'scripture' => '',
        ]);

        $this->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonPath('year_theme', null);
    }
}
