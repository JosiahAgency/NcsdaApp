<?php

namespace App\Filament\Resources\PeriodThemes\Tables;

use App\Filament\Resources\PeriodThemes\PeriodThemeResource;
use App\Models\PeriodTheme;
use Filament\Actions\CreateAction;
use Filament\Actions\EditAction;
use Filament\Support\Enums\FontWeight;
use Filament\Support\Enums\TextSize;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\Layout\Panel;
use Filament\Tables\Columns\Layout\Split;
use Filament\Tables\Columns\Layout\Stack;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;

class PeriodThemesTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn(Builder $query): Builder => $query
                ->where('period_type', 'year')
                ->with(['children' => fn($children) => $children->orderBy('period_number')])
                ->withCount([
                    'descendants as incomplete_quarters_count' => fn(Builder $query): Builder => $query
                        ->where('period_type', 'quarter')->unfilled(),
                    'descendants as incomplete_months_count' => fn(Builder $query): Builder => $query
                        ->where('period_type', 'month')->unfilled(),
                ]))
            ->defaultSort('year', 'desc')
            ->columns([
                Stack::make([
                    Split::make([
                        TextColumn::make('year')
                            ->badge()
                            ->color('primary')
                            ->icon(Heroicon::OutlinedCalendarDays)
                            ->sortable()
                            ->grow(false),

                        TextColumn::make('status')
                            ->state(fn(PeriodTheme $record): string => $record->timelineStatus())
                            ->badge()
                            ->color(fn(PeriodTheme $record): string => $record->timelineColor())
                            ->grow(false),
                    ]),
                    TextColumn::make('title')
                        ->placeholder('Theme title not added')
                        ->weight(FontWeight::Bold)
                        ->size(TextSize::Large)
                        ->color(fn(?string $state): ?string => blank($state) ? 'gray' : null)
                        ->description(fn(PeriodTheme $record): string => filled($record->scripture)
                            ? $record->scripture
                            : 'Scripture not added')
                        ->searchable(),
                    TextColumn::make('description')
                        ->placeholder('Add a short description for this year.')
                        ->color('gray')
                        ->lineClamp(2)
                        ->searchable(),
                    TextColumn::make('progress')
                        ->label('Completion')
                        ->state(fn(PeriodTheme $record): array => $record->completionBadges())
                        ->badge()
                        ->color(fn(string $state): string => $state === 'Complete' ? 'success' : 'warning')
                        ->icon(fn(string $state): Heroicon => $state === 'Complete'
                            ? Heroicon::OutlinedCheckCircle
                            : Heroicon::OutlinedExclamationTriangle),
                ])->space(3),
                Panel::make([
                    TextColumn::make('quarters_preview')
                        ->label('Quarters')
                        ->state(fn(PeriodTheme $record): array => $record->children
                            ->map(fn(PeriodTheme $quarter): string => $quarter->periodLabel() . ' · ' . ($quarter->title ?: 'Theme not added'))
                            ->all())
                        ->listWithLineBreaks()
                        ->color('gray'),
                ])->collapsible(),
            ])
            ->recordClasses(fn(PeriodTheme $record): ?string => $record->timelineStatus() === 'Current'
                ? 'ring-2 ring-primary-500/60'
                : null)
            ->contentGrid(['md' => 2, 'xl' => 3])
            ->recordUrl(fn(PeriodTheme $record): string => PeriodThemeResource::getUrl('view', ['record' => $record]))
            ->recordActions([
                EditAction::make()
                    ->label(fn(PeriodTheme $record): string => $record->isFilled() ? 'Edit' : 'Add theme')
                    ->icon(Heroicon::OutlinedPencilSquare)
                    ->color(fn(PeriodTheme $record): string => $record->isFilled() ? 'gray' : 'primary')
                    ->button()
                    ->size('sm'),
            ])
            ->emptyStateIcon(Heroicon::OutlinedCalendarDays)
            ->emptyStateHeading('No yearly themes yet')
            ->emptyStateDescription('Create a year to start planning its quarters and months.')
            ->emptyStateActions([
                CreateAction::make()->label('Add year'),
            ]);
    }
}
