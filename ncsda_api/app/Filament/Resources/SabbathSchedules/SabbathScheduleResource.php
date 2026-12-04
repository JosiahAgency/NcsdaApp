<?php

namespace App\Filament\Resources\SabbathSchedules;

use App\Filament\Resources\SabbathSchedules\Pages\CreateSabbathSchedule;
use App\Filament\Resources\SabbathSchedules\Pages\EditSabbathSchedule;
use App\Filament\Resources\SabbathSchedules\Pages\ListSabbathSchedules;
use App\Filament\Resources\SabbathSchedules\Pages\ViewSabbathSchedule;
use App\Filament\Resources\SabbathSchedules\Schemas\SabbathScheduleForm;
use App\Filament\Resources\SabbathSchedules\Schemas\SabbathScheduleInfolist;
use App\Filament\Resources\SabbathSchedules\Tables\SabbathSchedulesTable;
use App\Models\SabbathSchedule;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;

class SabbathScheduleResource extends Resource
{
    protected static ?string $model = SabbathSchedule::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRectangleStack;

    protected static ?string $recordTitleAttribute = 'sabbath_date';

    public static function form(Schema $schema): Schema
    {
        return SabbathScheduleForm::configure($schema);
    }

    public static function infolist(Schema $schema): Schema
    {
        return SabbathScheduleInfolist::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return SabbathSchedulesTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [
            //
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListSabbathSchedules::route('/'),
            'create' => CreateSabbathSchedule::route('/create'),
            'view' => ViewSabbathSchedule::route('/{record}'),
            'edit' => EditSabbathSchedule::route('/{record}/edit'),
        ];
    }
}
