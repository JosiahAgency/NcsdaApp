<?php

namespace App\Filament\Resources\ProgramEvents\Pages;

use App\Filament\Resources\ProgramEvents\ProgramEventResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListProgramEvents extends ListRecords
{
    protected static string $resource = ProgramEventResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
        ];
    }
}
