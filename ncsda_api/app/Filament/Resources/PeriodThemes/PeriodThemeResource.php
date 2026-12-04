<?php

namespace App\Filament\Resources\PeriodThemes;

use App\Filament\Resources\PeriodThemes\Pages\CreatePeriodTheme;
use App\Filament\Resources\PeriodThemes\Pages\EditPeriodTheme;
use App\Filament\Resources\PeriodThemes\Pages\ListPeriodThemes;
use App\Filament\Resources\PeriodThemes\Pages\ViewPeriodTheme;
use App\Filament\Resources\PeriodThemes\RelationManagers\ChildrenRelationManager;
use App\Filament\Resources\PeriodThemes\Schemas\PeriodThemeForm;
use App\Filament\Resources\PeriodThemes\Schemas\PeriodThemeInfolist;
use App\Filament\Resources\PeriodThemes\Tables\PeriodThemesTable;
use App\Models\PeriodTheme;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;

class PeriodThemeResource extends Resource
{
    protected static ?string $model = PeriodTheme::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::CalendarDays;

    protected static ?string $navigationLabel = 'Yearly Themes';

    protected static ?string $modelLabel = 'yearly theme';

    protected static ?string $pluralModelLabel = 'yearly themes';

    protected static ?string $recordTitleAttribute = 'title';

    public static function form(Schema $schema): Schema
    {
        return PeriodThemeForm::configure($schema);
    }

    public static function infolist(Schema $schema): Schema
    {
        return PeriodThemeInfolist::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return PeriodThemesTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [
            ChildrenRelationManager::class,
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListPeriodThemes::route('/'),
            'create' => CreatePeriodTheme::route('/create'),
            'view' => ViewPeriodTheme::route('/{record}'),
            'edit' => EditPeriodTheme::route('/{record}/edit'),
        ];
    }
}
