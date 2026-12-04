<?php

namespace App\Filament\Resources\ProgramEvents;

use App\Filament\Resources\ProgramEvents\Pages\CreateProgramEvent;
use App\Filament\Resources\ProgramEvents\Pages\EditProgramEvent;
use App\Filament\Resources\ProgramEvents\Pages\ListProgramEvents;
use App\Filament\Resources\ProgramEvents\Pages\ViewProgramEvent;
use App\Filament\Resources\ProgramEvents\Schemas\ProgramEventForm;
use App\Filament\Resources\ProgramEvents\Schemas\ProgramEventInfolist;
use App\Filament\Resources\ProgramEvents\Tables\ProgramEventsTable;
use App\Models\ProgramEvent;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;

class ProgramEventResource extends Resource
{
    protected static ?string $model = ProgramEvent::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRectangleStack;

    protected static ?string $recordTitleAttribute = 'title';

    public static function form(Schema $schema): Schema
    {
        return ProgramEventForm::configure($schema);
    }

    public static function infolist(Schema $schema): Schema
    {
        return ProgramEventInfolist::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return ProgramEventsTable::configure($table);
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
            'index' => ListProgramEvents::route('/'),
            'create' => CreateProgramEvent::route('/create'),
            'view' => ViewProgramEvent::route('/{record}'),
            'edit' => EditProgramEvent::route('/{record}/edit'),
        ];
    }
}
