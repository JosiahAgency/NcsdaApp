<?php

namespace Tests\Feature;

use App\Filament\Resources\PeriodThemes\Pages\ListPeriodThemes;
use App\Filament\Resources\PeriodThemes\Pages\ViewPeriodTheme;
use App\Filament\Resources\PeriodThemes\RelationManagers\ChildrenRelationManager;
use App\Models\PeriodTheme;
use App\Models\User;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class PeriodThemeResourceTest extends TestCase
{
    use RefreshDatabase;

    public function test_yearly_themes_index_excludes_quarters_and_months(): void
    {
        $yearTheme = $this->createYearTheme();
        $quarterTheme = $yearTheme->children()->where('period_number', 1)->firstOrFail();

        $this->preparePanel();

        Livewire::test(ListPeriodThemes::class)
            ->assertOk()
            ->assertSee('Annual overview')
            ->assertSee('Annual theme')
            ->assertSee('4 quarters')
            ->assertCanSeeTableRecords([$yearTheme])
            ->assertCanNotSeeTableRecords([$quarterTheme]);
    }

    public function test_year_and_quarter_views_show_their_child_themes(): void
    {
        $yearTheme = $this->createYearTheme();
        $quarterTheme = $yearTheme->children()->where('period_number', 1)->firstOrFail();
        $this->preparePanel();

        Livewire::test(ViewPeriodTheme::class, ['record' => $yearTheme->getRouteKey()])
            ->assertOk()
            ->assertSee('2026 Yearly Theme')
            ->assertSee('Reflection')
            ->assertSee('Details')
            ->assertSeeLivewire(ChildrenRelationManager::class);

        Livewire::test(ChildrenRelationManager::class, [
            'ownerRecord' => $yearTheme,
            'pageClass' => ViewPeriodTheme::class,
        ])
            ->assertOk()
            ->assertSee('3 months')
            ->assertCanSeeTableRecords($yearTheme->children);

        Livewire::test(ChildrenRelationManager::class, [
            'ownerRecord' => $quarterTheme,
            'pageClass' => ViewPeriodTheme::class,
        ])
            ->assertOk()
            ->assertCanSeeTableRecords($quarterTheme->children);
    }

    private function createYearTheme(): PeriodTheme
    {
        return PeriodTheme::create([
            'period_type' => 'year',
            'year' => 2026,
            'period_number' => 0,
            'title' => 'Annual theme',
            'scripture' => 'Romans 15:13',
            'ellen_white_quotation' => 'Year-level quotation.',
        ]);
    }

    private function preparePanel(): void
    {
        Filament::setCurrentPanel('admin');
        $this->actingAs(User::factory()->create());
    }
}
