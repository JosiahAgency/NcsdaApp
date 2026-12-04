<?php

namespace App\Filament\Resources\PeriodThemes\Schemas;

use App\Models\PeriodTheme;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Callout;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Validation\Rules\Unique;

class PeriodThemeForm
{
    /** Edit page. */
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Callout::make(fn(?PeriodTheme $record): string => $record?->fullLabel() ?? 'Theme')
                    ->description('Level, period and parent are fixed once a theme is created.')
                    ->icon(Heroicon::OutlinedCalendarDays)
                    ->info()
                    ->columnSpanFull(),
                Section::make('Theme')
                    ->schema(self::themeFields())
                    ->columns(2)
                    ->columnSpanFull(),
            ]);
    }

    /**
     * @return array<int, TextInput|Textarea>
     */
    private static function themeFields(): array
    {
        return [
            TextInput::make('title')
                ->required()
                ->maxLength(255)
                ->autofocus(),
            TextInput::make('scripture')
                ->required()
                ->maxLength(255)
                ->placeholder('e.g. Philippians 4:13'),
            Textarea::make('ellen_white_quotation')
                ->label('Ellen White quotation')
                ->required()
                ->rows(4)
                ->autosize()
                ->columnSpanFull(),
            Textarea::make('description')
                ->rows(3)
                ->autosize()
                ->nullable()
                ->helperText('Shown on the theme card. One or two sentences works best.')
                ->columnSpanFull(),
        ];
    }

    public static function configureYear(Schema $schema): Schema
    {
        return $schema
            ->components([
                Callout::make('Quarters and months are created for you')
                    ->description('Saving this year generates 4 quarters and 12 months, ready to fill in.')
                    ->info()
                    ->columnSpanFull(),
                TextInput::make('year')
                    ->label('Year')
                    ->required()
                    ->numeric()
                    ->minValue(1)
                    ->maxValue(65535)
                    ->default(now()->year)
                    ->unique(
                        table: 'period_themes',
                        column: 'year',
                        modifyRuleUsing: fn(Unique $rule): Unique => $rule->where('period_type', 'year'),
                    ),
            ]);
    }

    /** Relation-manager edit modal. The modal heading already says which period it is. */
    public static function configureTheme(Schema $schema): Schema
    {
        return $schema
            ->components(self::themeFields())
            ->columns(2);
    }
}
