<?php

namespace App\Filament\Resources\PeriodThemes\RelationManagers;

use App\Filament\Resources\PeriodThemes\PeriodThemeResource;
use App\Filament\Resources\PeriodThemes\Schemas\PeriodThemeForm;
use App\Models\PeriodTheme;
use Filament\Actions\EditAction;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Support\Enums\FontWeight;
use Filament\Support\Enums\TextSize;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\Layout\Panel;
use Filament\Tables\Columns\Layout\Split;
use Filament\Tables\Columns\Layout\Stack;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use LogicException;

class ChildrenRelationManager extends RelationManager
{
    protected static string $relationship = 'children';

    public static function getTitle(Model $ownerRecord, string $pageClass): string
    {
        return $ownerRecord instanceof PeriodTheme && $ownerRecord->period_type === 'year'
            ? 'Quarters'
            : 'Months';
    }

    public function form(Schema $schema): Schema
    {
        return PeriodThemeForm::configureTheme($schema);
    }

    public function table(Table $table): Table
    {
        $isYearOwner = $this->getPeriodThemeOwner()->period_type === 'year';

        return $table
            ->modifyQueryUsing(fn(Builder $query): Builder => $isYearOwner
                ? $query
                    ->with(['children' => fn($months) => $months->orderBy('period_number')])
                    ->withCount([
                        'children as incomplete_months_count' => fn(Builder $months): Builder => $months->unfilled(),
                    ])
                : $query)
            ->recordTitleAttribute('period_label')
            ->defaultSort('period_number')
            ->columns([
                Stack::make([
                    Split::make([
                        TextColumn::make('period_label')
                            ->label($isYearOwner ? 'Quarter' : 'Month')
                            ->badge()
                            ->color('primary')
                            ->icon(Heroicon::OutlinedCalendarDays)
                            ->grow(false),
                        TextColumn::make('status')
                            ->state(fn(PeriodTheme $record): string => $record->timelineStatus())
                            ->badge()
                            ->color(fn(PeriodTheme $record): string => $record->timelineColor())
                            ->grow(false),
                    ]),
                    TextColumn::make('title')
                        ->label('Theme')
                        ->placeholder('Theme title not added')
                        ->weight(FontWeight::Bold)
                        ->size(TextSize::Large)
                        ->color(fn(?string $state): ?string => blank($state) ? 'gray' : null)
                        ->description(fn(PeriodTheme $record): string => filled($record->scripture)
                            ? $record->scripture
                            : 'Scripture not added')
                        ->searchable(),
                    TextColumn::make('description')
                        ->placeholder('Add a short description to round out this theme.')
                        ->color('gray')
                        ->lineClamp(2),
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
                    TextColumn::make('months_preview')
                        ->label('Months')
                        ->state(fn(PeriodTheme $quarter): array => $quarter->children
                            ->map(fn(PeriodTheme $month): string => $month->periodLabel() . ' · ' . ($month->title ?: 'Theme not added'))
                            ->all())
                        ->listWithLineBreaks()
                        ->color('gray'),
                ])->collapsible()->visible($isYearOwner),
            ])
            ->filters([
                Filter::make('unfilled')
                    ->label('Needs a theme')
                    ->toggle()
                    ->query(fn(Builder $query): Builder => $query->unfilled()),
            ])
            ->recordClasses(fn(PeriodTheme $record): ?string => $record->timelineStatus() === 'Current'
                ? 'ring-2 ring-primary-500/60'
                : null)
            ->contentGrid(['md' => 2, 'xl' => 3])
            ->recordUrl(fn(PeriodTheme $record): string => PeriodThemeResource::getUrl('view', ['record' => $record]))
            ->recordActions([
                EditAction::make()
                    ->modalHeading(fn(PeriodTheme $record): string => 'Edit ' . $record->fullLabel() . ' theme')
                    ->label(fn(PeriodTheme $record): string => $record->isFilled() ? 'Edit' : 'Add theme')
                    ->icon(Heroicon::OutlinedPencilSquare)
                    ->color(fn(PeriodTheme $record): string => $record->isFilled() ? 'gray' : 'primary')
                    ->button()
                    ->size('sm'),
            ]);
    }

    private function getPeriodThemeOwner(): PeriodTheme
    {
        $ownerRecord = $this->getOwnerRecord();

        if (!$ownerRecord instanceof PeriodTheme) {
            throw new LogicException('The child theme manager requires a period theme owner.');
        }

        return $ownerRecord;
    }
}
