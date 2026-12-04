<?php

namespace App\Filament\Resources\PeriodThemes\Schemas;

use App\Filament\Resources\PeriodThemes\PeriodThemeResource;
use App\Models\PeriodTheme;
use Filament\Infolists\Components\TextEntry;
use Filament\Schemas\Components\Callout;
use Filament\Schemas\Components\Flex;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Group;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Enums\FontWeight;
use Filament\Support\Enums\TextSize;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\HtmlString;

class PeriodThemeInfolist
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Callout::make(fn(PeriodTheme $record): string => $record->incompleteSummary())
                    ->description(fn(PeriodTheme $record): HtmlString => $record->gapDetails())
                    ->warning()
                    ->color(null)
                    ->visible(fn(PeriodTheme $record): bool => !$record->isComplete())
                    ->columnSpanFull(),

                Grid::make(['default' => 1, 'lg' => 3])
                    ->schema([
                        Group::make([
                            Section::make()
                                ->schema([
                                    Flex::make([
                                        TextEntry::make('period_label')
                                            ->hiddenLabel()
                                            ->badge()
                                            ->color('primary')
                                            ->icon(Heroicon::OutlinedCalendarDays)
                                            ->grow(false),
                                        TextEntry::make('status')
                                            ->hiddenLabel()
                                            ->state(fn(PeriodTheme $record): string => $record->timelineStatus())
                                            ->badge()
                                            ->color(fn(PeriodTheme $record): string => $record->timelineColor())
                                            ->grow(false),
                                    ]),
                                    TextEntry::make('title')
                                        ->hiddenLabel()
                                        ->size(TextSize::Large)
                                        ->weight(FontWeight::Bold)
                                        ->placeholder('Theme title not added'),
                                    TextEntry::make('scripture')
                                        ->hiddenLabel()
                                        ->icon(Heroicon::OutlinedBookOpen)
                                        ->color('primary')
                                        ->placeholder('Scripture not added'),
                                ]),

                            Section::make('Reflection')
                                ->icon(Heroicon::OutlinedChatBubbleLeftRight)
                                ->schema([
                                    TextEntry::make('ellen_white_quotation')
                                        ->label('Ellen White quotation')
                                        ->placeholder('No quotation added')
                                        ->prose()
                                        ->extraAttributes(['class' => 'italic']),
                                    TextEntry::make('description')
                                        ->placeholder('No description added')
                                        ->prose(),
                                ]),
                        ])->columnSpan(['lg' => 2]),

                        Group::make([
                            Section::make('Details')
                                ->icon(Heroicon::OutlinedInformationCircle)
                                ->schema([
                                    TextEntry::make('progress')
                                        ->label('Completion')
                                        ->state(fn(PeriodTheme $record): array => $record->completionBadges())
                                        ->badge()
                                        ->color(fn(string $state): string => $state === 'Complete' ? 'success' : 'warning'),
                                    TextEntry::make('year')
                                        ->badge()
                                        ->color('gray'),
                                    TextEntry::make('parent.period_label')
                                        ->label('Part of')
                                        ->placeholder('Top-level yearly theme')
                                        ->url(fn(PeriodTheme $record): ?string => $record->parent
                                            ? PeriodThemeResource::getUrl('view', ['record' => $record->parent])
                                            : null),
                                    TextEntry::make('updated_at')
                                        ->label('Last updated')
                                        ->since()
                                        ->dateTimeTooltip(),
                                ]),
                        ])->columnSpan(['lg' => 1]),
                    ])
                    ->columnSpanFull(),
            ]);
    }
}
